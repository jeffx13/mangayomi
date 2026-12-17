import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:shiori/shiori.dart';

/// Drops a link that arrives again right after the same one: some platforms
/// deliver it twice. After [window] the same link counts again, so retrying
/// one that was cancelled or rejected works.
class LinkDebounce {
  LinkDebounce({this.window = const Duration(seconds: 2)});

  final Duration window;
  Uri? _uri;
  DateTime? _at;

  bool isRepeat(Uri uri, DateTime now) {
    final repeat = uri == _uri && now.difference(_at!) < window;
    _uri = uri;
    _at = now;
    return repeat;
  }
}

/// Handles `mangayomi://add-repo` and `mangayomi://add-button` links, each
/// behind a dialog that shows what it would add, and `mangayomi://continue`,
/// which opens the last title.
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

  /// Puts Continue, as [title], in the menu of the app's icon on an iPhone's
  /// home screen. It comes back as its link.
  static Future<void> offerContinue(String title) async {
    if (!Platform.isIOS) return;
    await const MethodChannel(
      'com.kodjodevf.mangayomi.icon_menu',
    ).invokeMethod('offer', {'title': title, 'link': 'mangayomi://continue'});
  }

  bool _continueAsked = false;

  /// Opens the last title if a link asked for it, once the app is in front and
  /// unlocked: a video would play behind the lock. To be called when either
  /// may have changed.
  void continueIfAsked() {
    final context = navigatorKey.currentContext;
    if (!_continueAsked ||
        context == null ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        _ref.read(appLockedProvider)) {
      return;
    }
    _continueAsked = false;
    // What is open is the last title already.
    if (isReadingScreen(_ref.read(routerCurrentLocationStateProvider))) return;
    unawaited(resumeLatestHistory(context));
  }

  Future<void> _handle(Uri uri) async {
    switch (uri.host) {
      case "continue":
        _continueAsked = true;
        // At launch it arrives before the first frame.
        await WidgetsBinding.instance.endOfFrame;
        continueIfAsked();
      case "add-repo":
        final repoName = uri.queryParameters["repo_name"];
        final repoUrl = uri.queryParameters["repo_url"];
        final mangaRepoUrls = uri.queryParametersAll["manga_url"];
        final animeRepoUrls = uri.queryParametersAll["anime_url"];
        final novelRepoUrls = uri.queryParametersAll["novel_url"];
        final context = navigatorKey.currentContext;
        if (context == null || !context.mounted) return;
        final l10n = context.l10n;
        // repo_name and repo_url are only labels the link chooses for
        // itself; the *_url lists are what actually gets installed. Show
        // those, or a link can borrow a trusted repo's name for its own.
        final sourcesToAdd = [
          for (final url in mangaRepoUrls ?? const <String>[])
            (l10n.manga, url),
          for (final url in animeRepoUrls ?? const <String>[])
            (l10n.anime, url),
          for (final url in novelRepoUrls ?? const <String>[])
            (l10n.novel, url),
        ];
        if (sourcesToAdd.isEmpty) return;
        showDialog(
          context: navigatorKey.currentContext!,
          builder: (BuildContext context) {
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
                    for (final (type, url) in sourcesToAdd)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: SelectableText(l10n.label_value(type, url)),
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

                    botToast(l10n.adding_repo);
                    final problem = await _repoProblem(l10n, [
                      ...mangaRepoUrls ?? [],
                      ...animeRepoUrls ?? [],
                      ...novelRepoUrls ?? [],
                    ]);

                    if (problem != null) {
                      botToast(problem);
                      return;
                    }

                    Future<void> addRepos(
                      ItemType type,
                      List<String>? urls,
                    ) async {
                      if (urls == null) return;
                      final current = _ref.read(
                        extensionsRepoStateProvider(type),
                      );
                      final existingUrls = current
                          .map((r) => r.jsonUrl?.trim().toLowerCase())
                          .whereType<String>()
                          .toSet();
                      final newRepos = urls
                          .where((e) {
                            final clean = e.trim().toLowerCase();
                            return !existingUrls.contains(clean) &&
                                !existingUrls.contains('$clean/') &&
                                !existingUrls.contains(
                                  clean.endsWith('/')
                                      ? clean.substring(0, clean.length - 1)
                                      : clean,
                                );
                          })
                          .map(
                            (e) => Repo(
                              name: repoName,
                              jsonUrl: e,
                              website: repoUrl,
                            ),
                          )
                          .toList();
                      if (newRepos.isEmpty) return;
                      final updated = [...current, ...newRepos];
                      await _ref
                          .read(extensionsRepoStateProvider(type).notifier)
                          .set(updated);
                    }

                    await Future.wait([
                      addRepos(ItemType.manga, mangaRepoUrls),
                      addRepos(ItemType.anime, animeRepoUrls),
                      addRepos(ItemType.novel, novelRepoUrls),
                    ]);
                    botToast(l10n.repo_added);
                  },
                ),
              ],
            );
          },
        );
        break;
      case "add-button":
        final buttonDataRaw = uri.queryParametersAll["button"];
        final context = navigatorKey.currentContext;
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
            // The button's code becomes an mpv Lua script, which can touch
            // the filesystem and spawn processes. Show every line of it
            // before it is saved, not just the title the link picked.
            final codeSections = [
              (l10n.custom_buttons_js_code, customButton.codePress),
              (l10n.custom_buttons_js_code_long, customButton.codeLongPress),
              (l10n.custom_buttons_startup, customButton.codeStartup),
            ].where((s) => s.$2?.trim().isNotEmpty ?? false);
            await showDialog(
              context: navigatorKey.currentContext!,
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

  /// Why [urls] cannot be added, or null when each serves a source list.
  Future<String?> _repoProblem(AppLocalizations l10n, List<String> urls) async {
    final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
    for (final url in urls) {
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme || !uri.scheme.startsWith('http')) {
        return l10n.unsupported_repo;
      }
      final String body;
      try {
        body = (await http.get(uri).timeout(const Duration(seconds: 20))).body;
      } catch (_) {
        return l10n.repo_unreachable;
      }
      try {
        final sourceList = (jsonDecode(body) as List).map(
          (e) => Source.fromJson(e),
        );
        if (sourceList.firstOrNull?.name == null) return l10n.unsupported_repo;
      } catch (err, stackTrace) {
        recordError(err, stack: stackTrace, source: 'main');
        return l10n.unsupported_repo;
      }
    }
    return null;
  }
}
