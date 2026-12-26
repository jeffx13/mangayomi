import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/webview/in_app_browser.dart';
import 'package:mangayomi/modules/webview/linux_webview.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:share_plus/share_plus.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/share.dart';

class MangaWebView extends ConsumerStatefulWidget {
  final String url;
  final String title;

  /// Whether it shows a site's check, and closes with true once that lets the
  /// app in.
  final bool check;

  /// A script for its pages, for something the person is to be given on them:
  /// the page closes with the text it calls `give` with.
  final String? take;
  const MangaWebView({
    super.key,
    required this.url,
    required this.title,
    this.check = false,
    this.take,
  });

  @override
  ConsumerState<MangaWebView> createState() => _MangaWebViewState();
}

class _MangaWebViewState extends ConsumerState<MangaWebView> {
  MyInAppBrowser? browser;
  double _progress = 0;
  bool isNotWebviewWindow = false;
  bool _initialized = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (isWindows && !hasWebView) {
      // Without WebView2 the system's browser shows the page.
      unawaited(ExternalBrowser.open(widget.url));
      WidgetsBinding.instance.addPostFrameCallback((_) => _popWebviewRoute());
    } else if (Platform.isLinux || Platform.isWindows) {
      _runWebViewDesktop();
    } else {
      setState(() {
        isNotWebviewWindow = true;
      });
    }
  }

  @override
  void dispose() {
    // Also where the route is popped from outside (router, back): the window
    // and its cookie poll must not outlive the page.
    if (Platform.isLinux) {
      _linux.close();
    } else {
      _closeBrowser();
    }
    super.dispose();
  }

  /// The page's script, with [send] as the body of its `give`.
  String? _script(String send) => widget.take == null
      ? null
      : '(() => { const give = (value) => { $send };\n${widget.take} })();';

  late final _scripts = UnmodifiableListView([
    if (_script("window.flutter_inappwebview.callHandler('give', value)")
        case final script?)
      UserScript(
        source: script,
        injectionTime: UserScriptInjectionTime.AT_DOCUMENT_START,
      ),
  ]);

  void _control(InAppWebViewController controller) {
    _webViewController = controller;
    if (widget.take == null) return;
    controller.addJavaScriptHandler(
      handlerName: 'give',
      callback: (said) => _given('${said.first}'),
    );
  }

  void _given(String value) {
    if (Platform.isLinux) {
      _linux.close();
    } else {
      _closeBrowser();
    }
    _popWebviewRoute(value);
  }

  bool _browserClosed = false;

  /// Closes at most once: disposing twice throws "used after being disposed".
  void _closeBrowser() {
    if (_browserClosed) return;
    _browserClosed = true;
    if (browser != null && browser!.isOpened()) {
      browser!.close();
    }
    browser?.dispose();
  }

  late final _linux = LinuxWebView(
    onNavigation: (state) {
      if (!mounted) return;
      setState(() {
        _progress = state.isLoading ? 0 : 1;
        _canGoback = state.canGoBack;
        _canGoForward = state.canGoForward;
      });
    },
    onUrl: (url) {
      if (mounted && url != _url) setState(() => _url = url);
    },
    onClosed: _popWebviewRoute,
    onGiven: _given,
  );
  bool _routePopped = false;

  /// Pops this route at most once.
  void _popWebviewRoute([Object? result]) {
    if (_routePopped) return;
    _routePopped = true;
    if (mounted) {
      Navigator.pop(context, result);
    }
  }

  /// As the page is left: a site may have signed in without loading another.
  Future<void> _keepSignIn() async {
    try {
      if (_webViewController case final controller?) {
        await keepSignIn(controller, _url).timeout(const Duration(seconds: 2));
      }
    } catch (_) {
      // It is gone already, or stands still.
    }
  }

  /// After each page, whose cookies the app has by then.
  Future<void> _closeOncePassed() async {
    if (!widget.check || _routePopped || await siteStillAsks(widget.url)) {
      return;
    }
    if (Platform.isWindows) _closeBrowser();
    _popWebviewRoute(true);
  }

  Future<void> _runWebViewDesktop() async {
    String? ua = ref.watch(userAgentStateProvider);
    if (ua == defaultUserAgent) {
      ua = null;
    }
    if (Platform.isLinux) {
      // Like Windows, the controls live in this screen rather than in the
      // webview window, so the native title bar only shows the title and host.
      await _linux.open(
        widget.url,
        title: widget.title,
        size: MediaQuery.sizeOf(context),
        script: _script('window.given = value'),
      );
    } else {
      browser = MyInAppBrowser(
        scripts: _scripts,
        controller: _control,
        onProgress: (progress) async {
          final canGoback = await _webViewController?.canGoBack();
          final canGoForward = await _webViewController?.canGoForward();
          final title = await _webViewController?.getTitle();
          final url = await _webViewController?.getUrl();
          if (mounted) {
            setState(() {
              _progress = progress / 100;
              _url = url.toString();
              _title = title ?? _title;
              _canGoback = canGoback ?? false;
              _canGoForward = canGoForward ?? false;
            });
          }
        },
        onExitCallback: () {
          // The window has torn itself down: don't close or dispose it again.
          _browserClosed = true;
          _popWebviewRoute();
        },
        onLoaded: _closeOncePassed,
      );
      await browser!.openUrlRequest(
        urlRequest: URLRequest(url: WebUri(widget.url)),
        settings: InAppBrowserClassSettings(
          browserSettings: InAppBrowserSettings(
            presentationStyle: ModalPresentationStyle.POPOVER,
          ),
          webViewSettings: InAppWebViewSettings(
            isInspectable: kDebugMode,
            useShouldOverrideUrlLoading: true,
            userAgent: ua,
          ),
        ),
      );
    }
  }

  InAppWebViewController? _webViewController;
  late String _url = widget.url;
  late String _title = widget.title;
  bool _canGoback = false;
  bool _canGoForward = false;

  /// Why the first page did not open. iOS then shows nothing at all; a later
  /// page that fails leaves the one before it.
  String? _failure;
  bool _opened = false;

  void _reload() {
    if (Platform.isLinux) {
      _linux.reload();
    } else if (_failure == null) {
      _webViewController?.reload();
    } else {
      // Nothing is open that could be reloaded.
      _webViewController?.loadUrl(urlRequest: URLRequest(url: WebUri(_url)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context);
    return Material(
      child: SafeArea(
        child: PopScope(
          // With no page to go back to, the iPhone's edge swipe leaves.
          canPop: !_canGoback,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return _keepSignIn();
            final canGoback = await _webViewController?.canGoBack();
            if (canGoback ?? false) {
              _webViewController?.goBack();
            } else if (context.mounted) {
              context.pop();
            }
          },
          child: Column(
            children: [
              SizedBox(
                height: AppBar().preferredSize.height,
                child: Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        dense: true,
                        subtitle: Text(
                          _url,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.shiori.caption,
                        ),
                        title: Text(
                          _title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.shiori.text.row.copyWith(
                            color: context.shiori.color.fg,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        leading: IconButton(
                          tooltip: MaterialLocalizations.of(context)
                              .closeButtonTooltip,
                          onPressed: () async {
                            if (Platform.isLinux) {
                              _linux.close();
                              _popWebviewRoute();
                              return;
                            }
                            if (Platform.isWindows) {
                              await _keepSignIn();
                              _closeBrowser();
                            }
                            _popWebviewRoute();
                          },
                          icon: const Icon(Symbols.close_rounded, fill: 1),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      icon: Icon(
                        Symbols.arrow_back_rounded,
                        fill: 1,
                        color: _canGoback
                            ? null
                            : context.shiori.color.fg.withValues(
                                alpha: Alphas.disabled,
                              ),
                      ),
                      onPressed: _canGoback
                          ? () {
                              if (Platform.isLinux) {
                                _linux.back();
                              } else {
                                _webViewController?.goBack();
                              }
                            }
                          : null,
                    ),
                    IconButton(
                      tooltip: context.l10n.go_forward,
                      icon: Icon(
                        Symbols.arrow_forward_rounded,
                        fill: 1,
                        color: _canGoForward
                            ? null
                            : context.shiori.color.fg.withValues(
                                alpha: Alphas.disabled,
                              ),
                      ),
                      onPressed: _canGoForward
                          ? () {
                              if (Platform.isLinux) {
                                _linux.forward();
                              } else {
                                _webViewController?.goForward();
                              }
                            }
                          : null,
                    ),
                    ShioriMenuButton(
                      tooltip: MaterialLocalizations.of(context)
                          .moreButtonTooltip,
                      items: [
                        ShioriMenuItem(
                          label: l10n!.refresh,
                          icon: Symbols.refresh_rounded,
                          onSelected: _reload,
                        ),
                        ShioriMenuItem(
                          label: l10n.share,
                          icon: Symbols.share_rounded,
                          onSelected: () {
                            final box =
                                context.findRenderObject() as RenderBox?;
                            shareOrCopy(
                              ShareParams(
                                text: _url,
                                sharePositionOrigin:
                                    box!.localToGlobal(Offset.zero) & box.size,
                              ),
                            );
                          },
                        ),
                        ShioriMenuItem(
                          label: l10n.open_in_browser,
                          icon: Symbols.open_in_browser_rounded,
                          // flutter_inappwebview has no Linux support, so Linux
                          // opens the page in the browser the user chose.
                          onSelected: () => Platform.isLinux
                              ? ExternalBrowser.open(_url)
                              : InAppBrowser.openWithSystemBrowser(
                                  url: WebUri(_url),
                                ),
                        ),
                        null,
                        ShioriMenuItem(
                          label: l10n.clear_cookie,
                          icon: Symbols.cookie_rounded,
                          destructive: true,
                          onSelected: () async {
                            if (Platform.isLinux) WebviewWindow.clearAll();
                            await MClient.deleteAllCookies(_url);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _progress < 1.0
                  // The Linux webview only says whether it is loading.
                  ? ShioriProgressBar(
                      value: Platform.isLinux ? null : _progress,
                      height: 2,
                    )
                  : Container(),
              if (isNotWebviewWindow)
                Expanded(
                  // A TV remote reaches into Android's WebView only once it has focus.
                  child: Stack(
                    children: [
                      Focus(
                        autofocus: isTv,
                        child: InAppWebView(
                          webViewEnvironment: webViewEnvironment,
                          initialUserScripts: _scripts,
                          onWebViewCreated: _control,
                          onLoadStart: (controller, url) async {
                            if (mounted) {
                              setState(() {
                                _url = url.toString();
                                _failure = null;
                              });
                            }
                          },
                          onReceivedError: (controller, request, error) {
                            if (_opened ||
                                !mounted ||
                                request.isForMainFrame == false ||
                                error.type == WebResourceErrorType.CANCELLED) {
                              return;
                            }
                            setState(() {
                              _failure = error.description;
                              _progress = 1;
                            });
                          },
                          shouldOverrideUrlLoading: (
                            controller,
                            navigationAction,
                          ) => navigationPolicy(navigationAction),
                          onPageCommitVisible: (_, _) => _opened = true,
                          onLoadStop: (controller, url) async {
                            await keepSignIn(controller, url.toString());
                            unawaited(_closeOncePassed());
                            if (mounted) {
                              setState(() {
                                _url = url.toString();
                              });
                            }
                          },
                          onProgressChanged: (controller, progress) async {
                            if (mounted) {
                              setState(() {
                                _progress = progress / 100;
                              });
                            }
                          },
                          onUpdateVisitedHistory:
                              (controller, url, isReload) async {
                                final canGoback = await controller.canGoBack();
                                final canGoForward = await controller
                                    .canGoForward();
                                final title = await controller.getTitle();
                                if (mounted) {
                                  setState(() {
                                    _url = url.toString();
                                    _title = title ?? _title;
                                    _canGoback = canGoback;
                                    _canGoForward = canGoForward;
                                  });
                                }
                              },
                          initialUrlRequest: URLRequest(
                            url: WebUri(widget.url),
                          ),
                        ),
                      ),
                      if (_failure case final failure?)
                        Positioned.fill(
                          child: ColoredBox(
                            color: context.shiori.color.ink0,
                            child: ErrorState(
                              detail: failure,
                              onRetry: _reload,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
