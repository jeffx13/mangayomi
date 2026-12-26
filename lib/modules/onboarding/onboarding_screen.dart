import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/modules/onboarding/widgets/language_list.dart';
import 'package:mangayomi/modules/onboarding/widgets/onboarding_controls.dart';
import 'package:mangayomi/modules/onboarding/widgets/onboarding_layout.dart';
import 'package:mangayomi/modules/onboarding/widgets/onboarding_steps.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:shiori/shiori.dart';

/// The nav destination for each library, so a library the user does not read
/// can be kept out of the bar.
const _libraryRoutes = {
  ItemType.manga: '/MangaLibrary',
  ItemType.anime: '/AnimeLibrary',
  ItemType.novel: '/NovelLibrary',
};

/// The first run of a fresh install: language, libraries, and a repository, of
/// which none is suggested or shipped. Every step can be skipped.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mounted above the router's Navigator, so tooltips, selection handles and
    // dialogs need one of its own; state lives in the route.
    return Navigator(
      // A link that adds a repository asks from here meanwhile.
      key: onboardingNavigatorKey,
      onGenerateRoute: (_) => PageRouteBuilder(
        pageBuilder: (_, _, _) => const _OnboardingBody(),
        // The screen is already being faded in by the caller; a second
        // transition here would fight it.
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }
}

class _OnboardingBody extends ConsumerStatefulWidget {
  const _OnboardingBody();

  @override
  ConsumerState<_OnboardingBody> createState() => _OnboardingScreenState();
}

enum _Step { language, libraries, repository }

class _OnboardingScreenState extends ConsumerState<_OnboardingBody>
    with WidgetsBindingObserver {
  final _controller = TextEditingController();

  /// What the two halves hold goes along when the screen is turned.
  final _words = GlobalKey();
  final _controls = GlobalKey();

  _Step _step = _firstStep;

  /// New words arrive from the side the step came from.
  bool _forward = true;

  /// A TV only reads anime; elsewhere a replay starts with the libraries the
  /// user kept.
  late final Set<ItemType> _libraries = isTv
      ? {ItemType.anime}
      : _shownLibraries();

  Set<ItemType> _shownLibraries() {
    final hidden = ref.read(hideItemsStateProvider);
    final shown = {
      for (final MapEntry(:key, :value) in _libraryRoutes.entries)
        if (!hidden.contains(value)) key,
    };
    return shown.isEmpty ? {...ItemType.values} : shown;
  }

  bool _adding = false;
  String? _error;
  Repo? _added;

  /// The libraries the added repositories have sources for.
  final Set<ItemType> _addedKinds = {};

  /// Whether a folder was added in the local folder section.
  bool _hasAddedLocalFolder = false;

  /// Whether a library arrived that still wants its repository.
  bool _cameBack = false;

  @override
  void initState() {
    super.initState();
    // Above the router, so neither PopScope nor BackButtonListener sees Back;
    // the newest observer is asked first.
    WidgetsBinding.instance.addObserver(this);
    // The very first question is asked in the reader's language when the
    // app speaks it, not in English.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(l10nLocaleStateProvider.notifier).adoptDeviceLocaleIfUnset();
        // A link that started the app is here before this screen.
        final invite = ref.read(linkedInviteProvider);
        if (invite != null) _pairWithLink(invite);
        final backup = ref.read(openedBackupProvider);
        if (backup != null) _restoreOpened(backup);
      }
    });
    // A TV skips the library step, which would write the choice.
    if (isTv) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _applyLibraries();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  /// Always handled, so Back never pops the router behind the first run.
  @override
  Future<bool> didPopRoute() async {
    if (await Navigator.of(context).maybePop()) return true;
    if (!_adding && _step != _firstStep) _back();
    return true;
  }

  /// One frame where motion is off: implicit animations assert on zero.
  Duration get _motion => ShioriMotion.reducedOf(context)
      ? const Duration(milliseconds: 1)
      : const Duration(milliseconds: 260);

  bool get _urlLooksValid {
    final text = _controller.text.trim();
    return text.isNotEmpty && Uri.tryParse(text)?.isAbsolute == true;
  }

  /// The chosen libraries in the order the nav bar shows them, so the
  /// repository step offers them the same way round.
  List<ItemType> get _chosen =>
      ItemType.values.where(_libraries.contains).toList();

  /// The steps that will actually be shown, in order.
  List<_Step> get _visibleSteps => [
    _Step.language,
    if (!isTv) _Step.libraries,
    _Step.repository,
  ];

  static const _Step _firstStep = _Step.language;

  void _next() {
    if (_step == _Step.language) {
      setState(() {
        _forward = true;
        _step = isTv ? _Step.repository : _Step.libraries;
      });
      return;
    }
    _applyLibraries();
    setState(() {
      _forward = true;
      _step = _Step.repository;
    });
  }

  /// A backup answers every question this screen asks.
  Future<void> _restore() async {
    // Nothing restored is nothing answered: backing out of the file picker
    // must not drop the reader into an empty library.
    if (await performRestore(context, ref) && mounted) _carryOn();
  }

  Future<void> _restoreOpened(String path) async {
    ref.read(openedBackupProvider.notifier).state = null;
    final restored = await restoreBackupFile(context, ref, path);
    await discardHandover(path);
    if (restored && mounted) _carryOn();
  }

  /// Takes the library from another device instead.
  Future<void> _pair() async {
    final pair = canScanInvites ? scanInvite : pasteInvite;
    if (await pair(context, ref) && mounted) _carryOn();
  }

  Future<void> _pairWithLink(PairingInvite invite) async {
    ref.read(linkedInviteProvider.notifier).state = null;
    final paired = await joinHost(context, ref, invite, fromOutside: true);
    if (paired && mounted) _carryOn();
  }

  /// A Mihon, Aniyomi or Neko backup carries no repositories, so sources are
  /// still asked for.
  void _carryOn() {
    if (_hasAnyRepo) {
      ref.read(onboardingCompletedStateProvider.notifier).complete();
    } else {
      setState(() {
        _forward = true;
        _step = _Step.repository;
        _cameBack = true;
      });
    }
  }

  /// Whether any library has a repository, asked after a restore that may have
  /// brought some in.
  bool get _hasAnyRepo => ItemType.values.any(
    (type) => ref.read(extensionsRepoStateProvider(type)).isNotEmpty,
  );

  void _back() {
    final steps = _visibleSteps;
    final index = steps.indexOf(_step);
    if (index <= 0) return;
    setState(() {
      _forward = false;
      _step = steps[index - 1];
    });
  }

  /// Keeps the chosen libraries in the nav bar and hides the rest, leaving
  /// anything else already hidden alone.
  void _applyLibraries() {
    final hidden = ref.read(hideItemsStateProvider).toSet();
    for (final entry in _libraryRoutes.entries) {
      if (_libraries.contains(entry.key)) {
        hidden.remove(entry.value);
      } else {
        hidden.add(entry.value);
      }
    }
    ref.read(hideItemsStateProvider.notifier).set(hidden.toList());
  }

  Future<void> _addRepo() async {
    final l10n = l10nLocalizations(context)!;
    final url = _controller.text.trim();
    setState(() {
      _adding = true;
      _error = null;
    });
    try {
      final info = await ref.read(getRepoInfosProvider(jsonUrl: url).future);
      if (info == null) {
        setState(() => _error = l10n.onboarding_repo_failed);
        return;
      }
      await addRepository(ref, info);
      if (!mounted) return;
      setState(() {
        _added = info.repo;
        _addedKinds.addAll(info.kinds);
        _controller.clear();
      });
    } catch (e, stack) {
      // The advice is the same for any failure; the exception is only recorded.
      recordError(e, stack: stack, source: 'onboarding repository');
      setState(() => _error = l10n.onboarding_repo_failed);
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  /// With a repository added, leaves on its extensions list, else on the
  /// library.
  Future<void> _finish() async {
    if (_cameBack && _added != null) {
      final l10n = l10nLocalizations(context)!;
      if (sourcelessGroups().isNotEmpty) {
        await offerMissingSources(
          context,
          came: CameBack(
            title: l10n.missing_sources_title,
            summary: titlesInWords(l10n, mangaRepository.getFavorites()),
          ),
        );
      }
      if (mounted) {
        ref.read(onboardingCompletedStateProvider.notifier).complete();
      }
      return;
    }
    // The first library still read that a repository has sources for: any
    // other would be an extensions list with nothing in it.
    final landing = _chosen.where(_addedKinds.contains).firstOrNull;
    if (landing == null) {
      ref.read(onboardingCompletedStateProvider.notifier).complete();
      return;
    }
    ref
        .read(browseInitialTabProvider.notifier)
        .request(BrowseTab(landing, BrowseTabKind.extensions));
    ref.read(routerProvider).go('/browse');
    // Browse builds behind this screen first: fading over its first frame
    // stutters.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(onboardingCompletedStateProvider.notifier).complete();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // A link can add a repository while this is on screen.
    for (final type in ItemType.values) {
      ref.listen(extensionsRepoStateProvider(type), (before, repos) {
        if (repos.length <= (before?.length ?? 0)) return;
        setState(() {
          _added = repos.last;
          _addedKinds.add(type);
        });
      });
    }
    final l10n = l10nLocalizations(context)!;
    final theme = Theme.of(context);
    ref.listen(openedBackupProvider, (_, path) {
      if (path != null) _restoreOpened(path);
    });
    ref.listen(linkedInviteProvider, (_, invite) {
      if (invite != null) _pairWithLink(invite);
    });

    return Scaffold(
      body: SafeArea(
        // What scrolls runs under the home indicator, and ends clear of it.
        bottom: false,
        child: Stack(
          children: [
            _content(l10n, theme),
            // A way back to change an earlier answer. Absent on the first
            // step, where there is nothing behind it.
            if (_step != _firstStep)
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: EdgeInsets.all(isTv ? 12 : 4)
                      .add(tvOverscanHorizontalInsets(context)),
                  child: IconButton(
                    onPressed: _adding ? null : _back,
                    tooltip: l10n.go_back,
                    icon: const BackButtonIcon(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _content(AppLocalizations l10n, ThemeData theme) {
    final size = MediaQuery.sizeOf(context);
    final header = [
      // The bare mark, tinted: the color icon's white tile glares on dark.
      Image.asset(
        appMarkAsset,
        // Smaller where the last step's way on would be under the edge.
        height: isTv
            ? 96
            : size.height < 760 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.2
            ? 40
            : 80,
        color: theme.brightness == Brightness.light
            ? Colors.black
            : Colors.white,
        fit: BoxFit.contain,
      ),
      const SizedBox(height: ShioriSpace.s16),
      // Not tappable: going forward has to run through _next, which applies.
      OnboardingStepDots(
        steps: _visibleSteps.length,
        current: _visibleSteps.indexOf(_step),
        duration: _motion,
      ),
      const SizedBox(height: ShioriSpace.s16),
      KeyedSubtree(key: _words, child: _switched(_stepWords(l10n))),
    ];
    List<Widget> controls(double listHeight) => [
      KeyedSubtree(
        key: _controls,
        child: _switched(_stepBody(l10n, listHeight)),
      ),
    ];
    // The way on, which stays in reach however long the step is.
    final footer = [
      if (_step != _Step.repository) ...[
        ShioriButton(
          expand: true,
          onPressed: _next,
          label: l10n.onboarding_next,
        ),
        const SizedBox(height: ShioriSpace.s4),
      ],
      ShioriButton.quiet(
        onPressed: _adding ? null : _finish,
        label: _leaveLabel(l10n),
      ),
      // Typing a URL on a d-pad is miserable, so on a TV say plainly that
      // leaving now costs nothing.
      if (isTv && _step == _Step.repository && _added == null) ...[
        const SizedBox(height: ShioriSpace.s8),
        Text(
          l10n.onboarding_later,
          textAlign: TextAlign.center,
          style: context.shiori.caption,
        ),
      ],
    ];
    return OnboardingLayout(
      size: size,
      // From above the Scaffold, which takes the keyboard's from what it holds.
      bottomInset: math.max(
        MediaQuery.paddingOf(context).bottom,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      header: header,
      controls: controls,
      footer: footer,
      typing: MediaQuery.viewInsetsOf(context).bottom > 0,
    );
  }

  Widget _switched(Widget child) => OnboardingStepSwitcher(
    step: _step,
    forward: _forward,
    duration: _motion,
    child: child,
  );

  Widget _stepWords(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        _title(l10n),
        textAlign: TextAlign.center,
        style:
            (isTv
                    ? context.shiori.text.screenTitle
                    : context.shiori.text.seriesTitle)
                .copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.shiori.color.fg,
                ),
      ),
      const SizedBox(height: ShioriSpace.s12),
      Text(
        _body(l10n),
        textAlign: TextAlign.center,
        style: (isTv ? context.shiori.text.body : context.shiori.text.row)
            .copyWith(color: context.shiori.color.fgMuted, height: 1.45),
      ),
    ],
  );

  String _title(AppLocalizations l10n) => switch (_step) {
    _Step.language => l10n.onboarding_language_title,
    _Step.libraries => l10n.onboarding_title,
    _Step.repository => l10n.onboarding_repo_title,
  };

  String _body(AppLocalizations l10n) => switch (_step) {
    _Step.language => l10n.onboarding_language_body,
    _Step.libraries => l10n.onboarding_libraries_body,
    _Step.repository => l10n.onboarding_body,
  };

  String _leaveLabel(AppLocalizations l10n) =>
      _step == _Step.repository && (_added != null || _hasAddedLocalFolder)
      ? l10n.onboarding_continue
      : l10n.onboarding_skip;

  Widget _stepBody(AppLocalizations l10n, double listHeight) => switch (_step) {
    _Step.language => OnboardingLanguageList(maxHeight: listHeight),
    _Step.libraries => OnboardingLibrariesStep(
      libraries: _libraries,
      onLibraryToggled: (type) => setState(() {
        // One has to stay. An empty bar would have no library in it and the
        // next step nothing to arrange.
        if (!_libraries.remove(type)) {
          _libraries.add(type);
        } else if (_libraries.isEmpty) {
          _libraries.add(type);
        }
      }),
      onRestore: _restore,
      onPair: _pair,
    ),
    _Step.repository => OnboardingRepositoryStep(
      controller: _controller,
      isAdding: _adding,
      error: _error,
      added: _added,
      urlLooksValid: _urlLooksValid,
      onChanged: (_) => setState(() => _error = null),
      onSubmitted: (_) => _urlLooksValid && !_adding ? _addRepo() : null,
      onAddRepo: _addRepo,
      onFolderChanged: (hasFolder) =>
          setState(() => _hasAddedLocalFolder = hasFolder),
      onRestore: _restore,
      onPair: _pair,
    ),
  };
}
