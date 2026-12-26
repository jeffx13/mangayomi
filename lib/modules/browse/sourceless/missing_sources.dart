import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/sources/widgets/source_list_tile.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart'
    show libraryListDelay;
import 'package:mangayomi/utils/stream_throttle.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/fetch_item_sources.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// What a restore or a first sync brought, for the sheet that says it.
class CameBack {
  const CameBack({
    required this.title,
    this.summary,
    this.details = const [],
    this.byHand,
    this.rollBack,
    this.sources = true,
  });

  final String title;

  /// The titles that came, by kind or as the restore counted them.
  final String? summary;

  /// What else came along, or could not.
  final List<String> details;

  /// What is left to the reader.
  final String? byHand;

  /// Undoes it, once the sheet is closed.
  final Future<void> Function()? rollBack;

  /// False where the library is as it was, so there is nothing to install.
  final bool sources;
}

/// "7 manga, 5 anime and 5 novels.", or null without [titles].
String? titlesInWords(AppLocalizations l10n, Iterable<Manga> titles) {
  int count(ItemType type) => titles.where((t) => t.itemType == type).length;
  final kinds = [
    if (count(ItemType.manga) > 0) l10n.n_manga(count(ItemType.manga)),
    if (count(ItemType.anime) > 0) l10n.n_anime(count(ItemType.anime)),
    if (count(ItemType.novel) > 0) l10n.n_novels(count(ItemType.novel)),
  ];
  return switch (kinds) {
    [final a] => l10n.restored_one(a),
    [final a, final b] => l10n.restored_two(a, b),
    [final a, final b, final c] => l10n.restored_three(a, b, c),
    _ => null,
  };
}

enum _Closed { installed, rollBack }

/// To the repositories, and on to the sources once that page is left.
Future<void> _addRepository() async {
  final page = navigatorKey.currentContext;
  if (page == null) return;
  await page.push('/SourceRepositories');
  if (page.mounted) await offerMissingSources(page);
}

/// Says what [came] back, then offers to install the sources the library lacks.
/// Without [came] it opens only for those; false where it never opened.
Future<bool> offerMissingSources(BuildContext context, {CameBack? came}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final offers = came?.sources ?? true;
  // What came back can name repositories this device has not read.
  final unread = {
    if (offers && container.read(allRepositoriesProvider).isNotEmpty)
      for (final group in sourcelessGroups())
        if (group.offer == null) group.itemType,
  };
  Future<void> read() async {
    for (final type in unread) {
      try {
        final list = fetchItemSourcesListProvider(
          reFresh: true,
          itemType: type,
        );
        container.invalidate(list);
        await container.read(list.future);
      } catch (e, stack) {
        recordError(e, stack: stack, source: 'missing sources');
      }
    }
  }

  if (came == null) {
    await read();
    if (missingSources().isEmpty) return false;
  }
  final at = context.mounted ? context : navigatorKey.currentContext;
  if (at == null || !at.mounted) return false;
  final reading = came == null || unread.isEmpty ? null : read();
  final closed = await showShioriSheet<_Closed>(
    at,
    title: came?.title ?? at.l10n.missing_sources_title,
    builder: (_) => _SourcesSheet(
      came: came,
      reading: reading,
      noRepository: container.read(allRepositoriesProvider).isEmpty,
      // It asks for a repository in its next step.
      inWelcome: !container.read(onboardingCompletedStateProvider),
    ),
  );
  if (closed == _Closed.rollBack) await came!.rollBack!();
  if (closed == _Closed.installed || !offers) return true;
  // Also what no repository offers yet: one may be added later.
  Future<void> putOff() async {
    if (sourcelessGroups().isNotEmpty) await _putOff(true);
  }

  // Closed before the repositories were read: the line waits for them.
  if (reading == null) {
    await putOff();
  } else {
    unawaited(reading.then((_) => putOff()));
  }
  return true;
}

Future<void> _putOff(bool value) =>
    settingsRepository.update((s) => s.missingSourcesPutOff = value);

class _SourcesSheet extends StatefulWidget {
  const _SourcesSheet({
    required this.came,
    required this.reading,
    required this.noRepository,
    required this.inWelcome,
  });

  final CameBack? came;

  /// Ends once the repositories have been read.
  final Future<void>? reading;
  final bool noRepository;
  final bool inWelcome;

  @override
  State<_SourcesSheet> createState() => _SourcesSheetState();
}

class _SourcesSheetState extends State<_SourcesSheet> {
  late bool _reading = widget.reading != null;
  late List<SourcelessGroup> _groups = _lacking();

  /// Why each source, by id, would not install.
  final _failed = <int, String>{};

  List<SourcelessGroup> _lacking() =>
      widget.came?.sources ?? true ? sourcelessGroups() : const [];

  @override
  void initState() {
    super.initState();
    unawaited(
      widget.reading?.whenComplete(() {
        if (!mounted) return;
        setState(() {
          _reading = false;
          _groups = _lacking();
        });
      }),
    );
  }

  void _close([_Closed? how]) => Navigator.of(context).pop(how);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final came = widget.came;
    final missing = missingSources(_groups);
    final unoffered = _reading
        ? 0
        : _groups.where((g) => g.offer == null).map((g) => g.titles.length).sum;
    final wantsRepository =
        widget.noRepository && missing.isEmpty && unoffered > 0;
    final summary = came == null
        ? titlesInWords(l10n, [for (final m in missing) ...m.titles])
        : came.summary;
    // Not counted before every repository was read.
    final need = _reading || missing.isEmpty
        ? null
        : l10n.need_n_sources(missing.length);
    final details = came?.details ?? const <String>[];
    final body = tokens.text.body.copyWith(color: tokens.color.fgMuted);
    Widget aside(String text) => Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s16),
      child: Text(text, textAlign: TextAlign.center, style: tokens.caption),
    );
    // Nothing to install, so what is left to say stands above the way out.
    final said = [
      if (details.isEmpty)
        [?summary, ?need].join(' ')
      else ...[
        ?summary,
        ...details,
        ?need,
      ],
    ].where((text) => text.isNotEmpty).join('\n\n');
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        0,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (said.isNotEmpty) Text(said, style: body),
          const SizedBox(height: ShioriSpace.s16),
          if (missing.isNotEmpty) ...[
            // A long list scrolls by itself, so the button stays in sight.
            ConstrainedBox(
              constraints: BoxConstraints(
                // Three rows at least, on a low screen too.
                maxHeight: math.max(
                  MediaQuery.sizeOf(context).height * 0.35,
                  tokens.density.rowHeight * 3,
                ),
              ),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final (:source, :titles) in missing)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      minTileHeight: tokens.density.rowHeight,
                      leading: SourceIcon(iconUrl: source.iconUrl),
                      title: Text(source.name ?? ''),
                      // Its kind, as a source can be there for two of them.
                      subtitle: Text.rich(
                        TextSpan(
                          text: [
                            source.itemType.localized(l10n),
                            if ((source.lang ?? '').isNotEmpty)
                              languageName(context, source.lang!.toLowerCase()),
                            l10n.sourceless_count(titles.length),
                          ].join(' · '),
                          children: [
                            if (_failed[source.id] case final reason?)
                              TextSpan(
                                text: '\n$reason',
                                style: TextStyle(
                                  color: tokens.color.error.foreground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: ShioriSpace.s16),
          ],
          if (_reading) ...[
            // Where the button comes, so that nothing is installed before it
            // counts them all.
            SizedBox(
              height: tokens.density.minTarget,
              child: const Center(child: ShioriLoading.inline()),
            ),
            const SizedBox(height: ShioriSpace.s8),
            ShioriButton.quiet(label: l10n.later, onPressed: _close),
          ] else if (missing.isNotEmpty) ...[
            InstallSourcesButton(
              sources: [for (final m in missing) m.source],
              label: missing.any((m) => _failed.containsKey(m.source.id))
                  ? l10n.retry_n_sources(missing.length)
                  : null,
              onFailed: (failed) => setState(() {
                _failed
                  ..clear()
                  ..addAll({
                    for (final (source, error) in failed)
                      source.id!: failureInWords(error),
                  });
              }),
              icon: null,
              expand: true,
              autofocus: isTv,
              onDone: (all) {
                if (!mounted) return;
                if (all) return _close(_Closed.installed);
                // What did install leaves the list.
                setState(() => _groups = _lacking());
              },
            ),
            const SizedBox(height: ShioriSpace.s8),
            ShioriButton.quiet(label: l10n.later, onPressed: _close),
          ] else ...[
            if (wantsRepository) ...[
              Text(l10n.sources_need_repository(unoffered), style: body),
              const SizedBox(height: ShioriSpace.s16),
            ],
            if (wantsRepository && !widget.inWelcome) ...[
              ShioriButton(
                label: l10n.add_repository,
                expand: true,
                autofocus: isTv,
                onPressed: () {
                  _close();
                  unawaited(_addRepository());
                },
              ),
              const SizedBox(height: ShioriSpace.s8),
              ShioriButton.quiet(label: l10n.later, onPressed: _close),
            ] else
              ShioriButton(
                label: l10n.ok,
                expand: true,
                autofocus: true,
                onPressed: _close,
              ),
          ],
          // Said above where a repository is asked for.
          if (unoffered > 0 && !wantsRepository)
            aside(l10n.missing_sources_unoffered(unoffered)),
          if (came?.byHand case final byHand?) aside(byHand),
          if (came?.rollBack != null) ...[
            const SizedBox(height: ShioriSpace.s8),
            ShioriButton.quiet(
              label: l10n.roll_back,
              onPressed: () => _close(_Closed.rollBack),
            ),
          ],
        ],
      ),
    );
  }
}

/// Installs [sources] at a tap, saying how far it is, then what failed.
class InstallSourcesButton extends ConsumerStatefulWidget {
  const InstallSourcesButton({
    super.key,
    required this.sources,
    this.label,
    this.icon = Symbols.download_rounded,
    this.expand = false,
    this.quiet = false,
    this.autofocus = false,
    this.onDone,
    this.onFailed,
  });

  final List<Source> sources;

  /// Takes what failed, to show where the sources are listed; a toast says it
  /// where not given.
  final ValueChanged<List<(Source, Object)>>? onFailed;

  /// "Install N sources" where not given.
  final String? label;
  final IconData? icon;
  final bool expand;

  /// Only its word, for a line that is about something else.
  final bool quiet;
  final bool autofocus;

  /// Told whether every one was installed.
  final ValueChanged<bool>? onDone;

  @override
  ConsumerState<InstallSourcesButton> createState() =>
      _InstallSourcesButtonState();
}

class _InstallSourcesButtonState extends ConsumerState<InstallSourcesButton> {
  /// Which of how many is being installed.
  (int, int)? _at;

  Future<void> _install() async {
    // The list may shrink under this while they install.
    final sources = [...widget.sources];
    final onDone = widget.onDone;
    setState(() => _at = (0, sources.length));
    final failed = await installSources(
      sources,
      androidProxyServer: ref.read(androidProxyServerStateProvider),
      onStart: (place) {
        if (mounted) setState(() => _at = (place, sources.length));
      },
    );
    final onFailed = widget.onFailed;
    for (final (_, error, stack) in failed) {
      if (onFailed == null) {
        toastError(error, stack: stack, source: 'install missing sources');
      } else {
        recordError(error, stack: stack, source: 'install missing sources');
      }
    }
    if (mounted) {
      onFailed?.call([
        for (final (source, error, _) in failed) (source, error),
      ]);
    }
    if (failed.isEmpty && sources.length > 1) {
      final context = navigatorKey.currentContext;
      if (context != null && context.mounted) {
        botToast(context.l10n.sources_installed(sources.length));
      }
    }
    if (mounted) setState(() => _at = null);
    onDone?.call(failed.isEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = switch (_at) {
      (_, 1) => l10n.sourceless_installing,
      (final place, final count) => l10n.installing_n_of(place + 1, count),
      null => widget.label ?? l10n.install_n_sources(widget.sources.length),
    };
    return ShioriButton(
      label: label,
      icon: widget.icon,
      variant: widget.quiet
          ? ShioriButtonVariant.quiet
          : ShioriButtonVariant.primary,
      expand: widget.expand,
      autofocus: widget.autofocus,
      onPressed: _at == null ? _install : null,
    );
  }
}

/// The sources the library waits for, worked out once, and again when a title
/// or a source comes or goes: it reads the whole library.
final missingSourcesProvider = Provider.autoDispose<List<MissingSource>>((ref) {
  // What of the titles the answer depends on; reading or watching them writes
  // them too.
  String titles() => mangaRepository
      .getFavorites()
      .map((m) => '${m.id}:${m.sourceId}:${m.source}:${m.lang}')
      .join();
  var before = titles();
  final changes = [
    // A library update writes every title in turn.
    throttleLatest(mangaRepository.watchLazy(), libraryListDelay).listen((_) {
      final now = titles();
      if (now == before) return;
      before = now;
      ref.invalidateSelf();
    }),
    throttleLatest(
      sourceRepository.watchLazy(),
      libraryListDelay,
    ).listen((_) => ref.invalidateSelf()),
  ];
  ref.onDispose(() {
    for (final change in changes) {
      change.cancel();
    }
  });
  return missingSources();
});

/// After "Later": what the library still can't open, until it is installed or
/// the line is closed. Takes no room otherwise.
class MissingSourcesLine extends ConsumerStatefulWidget {
  const MissingSourcesLine({super.key});

  @override
  ConsumerState<MissingSourcesLine> createState() => _MissingSourcesLineState();
}

class _MissingSourcesLineState extends ConsumerState<MissingSourcesLine> {
  final Stream<Settings> _settings = settingsRepository.watch();

  @override
  Widget build(BuildContext context) => StreamBuilder(
    // There from the first frame, or what is under it moves once.
    initialData: settingsRepository.currentOrNull,
    stream: _settings,
    // Stays listened to while nothing is shown: it can be listened to once.
    builder: (context, settings) => settings.data?.missingSourcesPutOff == true
        ? Consumer(builder: (context, ref, _) => _line(context, ref))
        : const SizedBox.shrink(),
  );

  Widget _line(BuildContext context, WidgetRef ref) {
    final missing = ref.watch(missingSourcesProvider);
    if (missing.isEmpty) {
      // Or a source removed later would bring back a line nobody put off.
      if (sourcelessGroups().isEmpty) unawaited(_putOff(false));
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final tokens = context.shiori;
    final waiting = missing.map((m) => m.titles.length).sum;
    final sentence =
        '${l10n.missing_sources_count(missing.length)} '
        '${l10n.missing_sources_waiting(waiting)}';
    final style = tokens.text.body.copyWith(color: tokens.color.fg);
    final buttons = [
      InstallSourcesButton(
        sources: [for (final m in missing) m.source],
        label: l10n.install,
        icon: null,
        quiet: true,
      ),
      IconButton(
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        icon: const Icon(Symbols.close_rounded),
        onPressed: () => unawaited(_putOff(false)),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: Material(
        color: tokens.color.ink1,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ShioriSpace.s12,
            top: ShioriSpace.s4,
            bottom: ShioriSpace.s4,
          ),
          child: LayoutBuilder(
            builder: (context, room) {
              const icon = 24 + ShioriSpace.s12;
              final install = _measured(context, l10n.install, tokens.text.row);
              final buttonsWide =
                  install.width +
                  2 * ShioriSpace.s16 +
                  tokens.density.minTarget;
              final beside = !_measured(
                context,
                sentence,
                style,
                room.maxWidth - icon - buttonsWide,
              ).didExceedMaxLines;
              return Column(
                children: [
                  Row(
                    children: [
                      const Icon(Symbols.extension_rounded),
                      const SizedBox(width: ShioriSpace.s12),
                      Expanded(child: Text(sentence, style: style)),
                      if (beside) ...buttons,
                    ],
                  ),
                  if (!beside)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: buttons,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// [text] laid out on up to two lines of [width], as a [Text] would be.
TextPainter _measured(
  BuildContext context,
  String text,
  TextStyle style, [
  double width = double.infinity,
]) => TextPainter(
  text: TextSpan(
    text: text,
    style: DefaultTextStyle.of(context).style.merge(style),
  ),
  maxLines: 2,
  textDirection: Directionality.of(context),
  textScaler: MediaQuery.textScalerOf(context),
)..layout(maxWidth: math.max(0, width));
