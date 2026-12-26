import 'dart:async';
import 'dart:convert';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/settings/browse/add_repository_dialog.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/modules/more/vocabulary/saved_word_actions.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/reader/reading_note.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:shiori/shiori.dart';

/// Some platforms deliver a link twice; after [window] it counts again.
class LinkDebounce {
  static const window = Duration(seconds: 2);
  Uri? _uri;
  DateTime? _at;

  bool isRepeat(Uri uri, DateTime now) {
    final repeat = uri == _uri && now.difference(_at!) < window;
    _uri = uri;
    _at = now;
    return repeat;
  }
}

/// Handles tabiyomi:// and mangayomi:// links, and pairs by a mangayomi-sync://
/// invite; what adds or pairs asks first.
class DeepLinks {
  DeepLinks(this._ref);

  final WidgetRef _ref;
  final _debounce = LinkDebounce();
  StreamSubscription<Uri>? _subscription;

  void listen() {
    _subscription = AppLinks().uriLinkStream.listen(
      (uri) async {
        if (_debounce.isRepeat(uri, DateTime.now())) return;
        try {
          await _handle(uri);
        } catch (error, stack) {
          recordError(error, stack: stack, source: 'deep link');
        }
      },
      onError: (Object error, StackTrace stack) =>
          recordError(error, stack: stack, source: 'deep link'),
    );
  }

  void dispose() => _subscription?.cancel();

  /// Puts Continue, as [title], in the menu of the app's icon on a phone's
  /// home screen. It comes back as its link.
  static Future<void> offerContinue(String title) async {
    if (!isMobile) return;
    await const MethodChannel('com.kodjodevf.mangayomi.icon_menu')
        .invokeMethod('offer', {'title': title, 'link': 'tabiyomi://continue'});
  }

  /// Where a link asked to go, until the app can.
  void Function(BuildContext context)? _asked;

  void continueIfAsked() {
    final context = navigatorKey.currentContext;
    if (_asked == null ||
        context == null ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        _ref.read(appLockedProvider)) {
      return;
    }
    final go = _asked!;
    _asked = null;
    go(context);
  }

  /// Whether a link or a file has said where to go since the app started.
  bool _linked = false;

  /// A file opened in the app leads elsewhere, as a link does.
  void leadElsewhere() => _linked = true;

  /// Opens again what was being read when the system closed the app, unless a
  /// link or a file leads elsewhere.
  Future<void> reopenReading() async {
    if (!isMobile || !_ref.read(onboardingCompletedStateProvider)) return;
    final chapter = await ReadingNote.take(DateTime.now());
    if (chapter == null || _linked) return;
    await _goWhenInFront((context) {
      // A file can arrive after this was asked for, as behind the lock.
      if (_linked) return;
      unawaited(pushMangaReaderView(context: context, chapter: chapter));
    });
  }

  Future<void> _goWhenInFront(void Function(BuildContext context) go) async {
    _asked = go;
    // At launch a link arrives before the first frame.
    await WidgetsBinding.instance.endOfFrame;
    continueIfAsked();
  }

  /// Closes a reader or the player, with what lies over it, before another
  /// page opens: it would go on playing behind it. Its dispose saves the place.
  void leaveReading() {
    final router = _ref.read(routerProvider);
    bool reading() => router.routerDelegate.currentConfiguration.matches.any(
      (match) =>
          match is ImperativeRouteMatch &&
          isReadingScreen(match.matches.uri.path),
    );
    while (reading() && router.canPop()) {
      router.pop();
    }
  }

  Future<void> _pair(Uri uri) async {
    final invite = PairingInvite.parse(uri.toString());
    if (invite == null) {
      final context = navigatorKey.currentContext;
      if (context != null) botToast(context.l10n.device_sync_link_invalid);
      return;
    }
    // The welcome screens stand in for the router's pages: they pair.
    if (!_ref.read(onboardingCompletedStateProvider)) {
      _ref.read(linkedInviteProvider.notifier).state = invite;
      return;
    }
    await _goWhenInFront((context) async {
      if (_ref.read(routerCurrentLocationStateProvider) != '/deviceSync') {
        unawaited(context.push('/deviceSync'));
        // The question goes on top of the page only once that is there.
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!context.mounted) return;
      await joinHost(context, _ref, invite, fromOutside: true);
    });
  }

  Future<void> _handle(Uri uri) async {
    _linked = true;
    if (uri.scheme == PairingInvite.scheme) return _pair(uri);
    // A file opened while the app runs on Windows. Elsewhere it comes by the
    // start's arguments or the system's own way.
    if (uri.isScheme('file')) {
      if (isWindows) {
        await openFiles(
          _ref,
          filesAmong(['$uri']),
          beforeRestore: leaveReading,
        );
      }
      return;
    }
    switch (uri.host) {
      case "continue":
        await _goWhenInFront((context) {
          // What is open is the last title already.
          final location = _ref.read(routerCurrentLocationStateProvider);
          if (!isReadingScreen(location)) {
            unawaited(resumeLatestHistory(context));
          }
        });
      case "updates":
        await _goWhenInFront((context) {
          leaveReading();
          context.go('/updates');
        });
      case "anki":
        // The next card opens AnkiMobile again, which takes an app in front.
        await _goWhenInFront(
          (context) => unawaited(
            ankiMobileReturned(
              uri,
              ankiTargets(_ref.read(bookReaderOptionsProvider)),
              context.l10n,
            ),
          ),
        );
      case "read":
        final manga = mangaRepository.findById(
          int.tryParse(uri.queryParameters['id'] ?? '') ?? -1,
        );
        if (manga == null) return;
        await _goWhenInFront((context) async {
          leaveReading();
          if (await openImported(
            ProviderScope.containerOf(context, listen: false),
            manga,
          )) {
            return;
          }
          if (context.mounted) {
            unawaited(context.push('/manga-reader/detail', extra: manga.id));
          }
        });
      case "title":
        final id = int.tryParse(uri.queryParameters['id'] ?? '');
        if (id == null || mangaRepository.findById(id) == null) return;
        await _goWhenInFront((context) {
          leaveReading();
          context.push('/manga-reader/detail', extra: id);
        });
      case "add-repo":
        // A link that started the app comes before there is anywhere to ask.
        await WidgetsBinding.instance.endOfFrame;
        final repoName = uri.queryParameters["repo_name"];
        final repoUrl = uri.queryParameters["repo_url"];
        // The address is added for whatever it has, however the link files it.
        final urls = <String>{
          for (final key in const ["manga_url", "anime_url", "novel_url"])
            ...?uri.queryParametersAll[key],
        };
        final context = _dialogContext;
        if (context == null || !context.mounted || urls.isEmpty) return;
        final l10n = context.l10n;
        showDialog(
          context: context,
          builder: (BuildContext context) {
            // The names are whatever the link chose: show the addresses, or it
            // could borrow a trusted repo's name.
            return ShioriDialog(
              title: l10n.add_repo,
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.label_value(l10n.name, repoName ?? l10n.unknown)),
                    const SizedBox(height: 8),
                    Text(l10n.label_value(l10n.url, repoUrl ?? l10n.unknown)),
                    const SizedBox(height: 16),
                    Text(l10n.add_repo_sources_to_add),
                    const SizedBox(height: 4),
                    for (final url in urls)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: SelectableText(url),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.add_repo_warning,
                      style: TextStyle(
                        color: context.shiori.color.error.foreground,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                ShioriButton.quiet(
                  label: l10n.cancel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
                ShioriButton(
                  label: l10n.add,
                  onPressed: () async {
                    if (context.mounted) Navigator.of(context).pop();
                    await _addRepositories(l10n, urls, repoName, repoUrl);
                  },
                ),
              ],
            );
          },
        );
        break;
      case "add-button":
        // A link that started the app comes before there is anywhere to ask.
        await WidgetsBinding.instance.endOfFrame;
        final buttonDataRaw = uri.queryParametersAll["button"];
        final context = _dialogContext;
        if (context == null || !context.mounted || buttonDataRaw == null) {
          return;
        }
        final l10n = context.l10n;
        for (final buttonRaw in buttonDataRaw) {
          final Object? buttonData;
          try {
            buttonData = jsonDecode(utf8.decode(base64.decode(buttonRaw)));
          } catch (_) {
            continue;
          }
          if (buttonData is Map<String, dynamic>) {
            final CustomButton customButton;
            try {
              customButton = CustomButton.fromJson(buttonData);
            } catch (_) {
              continue;
            }
            // The code becomes an mpv Lua script, which can touch files and
            // start processes: show all of it before saving.
            final codeSections = [
              (l10n.custom_buttons_js_code, customButton.codePress),
              (l10n.custom_buttons_js_code_long, customButton.codeLongPress),
              (l10n.custom_buttons_startup, customButton.codeStartup),
            ].where((s) => s.$2?.trim().isNotEmpty ?? false);
            await showDialog(
              context: _dialogContext!,
              builder: (BuildContext context) {
                return ShioriDialog(
                  title: l10n.custom_buttons_add,
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.label_value(
                            l10n.name,
                            customButton.title ?? l10n.unknown,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.custom_buttons_add_warning,
                          style: TextStyle(
                            color: context.shiori.color.error.foreground,
                          ),
                        ),
                        for (final (label, code) in codeSections) ...[
                          const SizedBox(height: 16),
                          Text(label),
                          const SizedBox(height: 4),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            color: context.shiori.color.ink2,
                            child: SelectableText(
                              code!,
                              style: context.shiori.text.badge.copyWith(
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  actions: [
                    ShioriButton.quiet(
                      label: l10n.cancel,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    ShioriButton(
                      label: l10n.add,
                      onPressed: () async {
                        if (context.mounted) Navigator.of(context).pop();
                        final pos = await customButtonRepository.count();
                        await customButtonRepository.save(
                          customButton
                            ..pos = pos
                            ..isFavourite = false
                            ..id = null,
                        );
                        botToast(l10n.custom_buttons_added);
                      },
                    ),
                  ],
                );
              },
            );
          }
        }
        break;
      default:
    }
  }

  /// Where a link's dialog opens: over the welcome screens while they are on.
  BuildContext? get _dialogContext =>
      navigatorKey.currentContext ?? onboardingNavigatorKey.currentContext;

  /// Adds what every one of [urls] has, or none of them when one can't be read.
  Future<void> _addRepositories(
    AppLocalizations l10n,
    Iterable<String> urls,
    String? name,
    String? website,
  ) async {
    botToast(l10n.adding_repo);
    final infos = <RepoInfo>[];
    for (final url in urls) {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.scheme.startsWith('http')) {
        botToast(l10n.unsupported_repo);
        return;
      }
      final RepoInfo? info;
      try {
        info = await _ref.read(getRepoInfosProvider(jsonUrl: url).future);
      } catch (error, stack) {
        recordError(error, stack: stack, source: 'deep link');
        botToast(l10n.repo_unreachable);
        return;
      }
      if (info == null) {
        botToast(l10n.unsupported_repo);
        return;
      }
      infos.add((
        repo: Repo(
          name: name ?? info.repo.name,
          jsonUrl: info.repo.jsonUrl,
          website: website ?? info.repo.website,
        ),
        kinds: info.kinds,
      ));
    }
    for (final info in infos) {
      await addRepository(_ref, info);
    }
    // Over the welcome screens there is no Browse to show yet.
    final context = navigatorKey.currentContext;
    botToast(
      l10n.repo_added,
      actions: context == null || !context.mounted
          ? const []
          : showExtensionsActions(_ref, context, {
              for (final info in infos) ...info.kinds,
            }),
    );
  }
}
