import 'dart:async';

import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The Cookie value of those of [cookies] that a page on [host] is sent: the
/// window's cookies are those of every site visited in it.
@visibleForTesting
String cookiesForHost(List<WebviewCookie> cookies, String host) => [
  for (final cookie in cookies)
    if (cookie.domain.replaceFirst(RegExp(r'^\.'), '') case final domain
        when host == domain || host.endsWith('.$domain'))
      '${cookie.name}=${cookie.value}',
].join(';');

/// The page on Linux, in a window of its own over the app's, which has the
/// controls. Its cookies are taken over every second.
class LinuxWebView {
  LinuxWebView({
    required this.onNavigation,
    required this.onUrl,
    required this.onClosed,
    required this.onGiven,
  });

  final void Function(WebviewNavigationState state) onNavigation;
  final void Function(String url) onUrl;

  /// The window was closed by its own frame.
  final VoidCallback onClosed;

  /// The page's script has set `window.given`.
  final void Function(String value) onGiven;

  Webview? _window;
  Timer? _cookieTimer;
  bool _closed = false;

  Future<void> open(
    String url, {
    required String title,
    required Size size,
    String? script,
  }) async {
    // Opened as a child of this window and centred on it, so size it to
    // cover the area below the toolbar.
    final window = await WebviewWindow.create(
      configuration: CreateConfiguration(
        title: title,
        brightness: Brightness.dark,
        titleBar: const TitleBarOptions(
          showNavigation: false,
          showReload: false,
        ),
        windowWidth: (size.width - 64).round(),
        windowHeight: (size.height - 180).round(),
      ),
    );
    // The page was left while the window was being made.
    if (_closed) return window.close();
    _window = window;
    final navigation = window.navigationState;
    navigation.addListener(() => onNavigation(navigation.value));
    if (script != null) {
      await window.addScriptToExecuteOnDocumentCreated(script);
    }
    _cookieTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await _takeCookies();
      if (script != null) await _takeGiven();
    });
    _window!
      ..launch(url)
      ..onClose.whenComplete(() {
        // The native window has already closed itself; mark it so close()
        // doesn't try to close it again.
        _closed = true;
        _cookieTimer?.cancel();
        onClosed();
      });
  }

  Future<void> _takeGiven() async {
    if (_closed) return;
    final said = await _window!.evaluateJavaScript("window.given ?? ''");
    final given = unquoteJsString(said as String? ?? '');
    if (given.isNotEmpty && !_closed) onGiven(given);
  }

  Future<void> _takeCookies() async {
    try {
      // location.href is the main frame's URL; the plugin's URL requests
      // also include iframes (ads, captchas). Quoted as JSON on Linux.
      final url = unquoteJsString(
        await _window!.evaluateJavaScript("location.href") as String? ?? '',
      );
      if (url.isEmpty || url == 'about:blank') return;
      final cookieList = await _window!.getAllCookies();
      final ua =
          (await _window!.evaluateJavaScript("navigator.userAgent"))
              as String? ??
          "";
      await MClient.setCookie(
        url,
        ua,
        null,
        cookie: cookiesForHost(cookieList, Uri.parse(url).host),
      );
      await LnReaderPreferences.keepWebStorage(
        url,
        (script) => _window!.evaluateJavaScript(script),
      );
      onUrl(url);
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'webview cookie poll');
    }
  }

  void reload() => _window?.reload();
  void back() => _window?.back();
  void forward() => _window?.forward();

  /// Closes at most once: a second close removes the WebView's FlView, and the GTK
  /// embedder then paints the invalid view (SIGSEGV).
  void close() {
    _cookieTimer?.cancel();
    if (_closed) return;
    _closed = true;
    _window?.close();
  }
}
