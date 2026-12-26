import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/modules/book_reader/book_links.dart';
import 'package:mangayomi/modules/book_reader/book_load.dart';
import 'package:mangayomi/modules/book_reader/book_page.dart';
import 'package:mangayomi/modules/book_reader/book_server.dart';
import 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;
import 'package:mangayomi/utils/log/logger.dart';
import 'package:url_launcher/url_launcher.dart';

class BookWebView extends StatelessWidget {
  const BookWebView({
    super.key,
    required this.server,
    required this.web,
    required this.page,
    required this.load,
    required this.onMessage,
  });

  final BookServer server;
  final bool web;
  final BookPage page;
  final BookLoad load;
  final Future<Object?> Function(List<dynamic> args) onMessage;

  @override
  Widget build(BuildContext context) => InAppWebView(
    webViewEnvironment: webViewEnvironment,
    initialUrlRequest: URLRequest(url: server.page(web: web)),
    initialSettings: InAppWebViewSettings(
      isInspectable: kDebugMode,
      transparentBackground: true,
      disableContextMenu: true,
      supportZoom: false,
      builtInZoomControls: false,
      textZoom: 100,
      verticalScrollBarEnabled: false,
      horizontalScrollBarEnabled: false,
      disallowOverScroll: true,
      allowsLinkPreview: false,
      allowsBackForwardNavigationGestures: false,
      useShouldOverrideUrlLoading: true,
      mediaPlaybackRequiresUserGesture: true,
    ),
    contextMenu: ContextMenu(
      settings: ContextMenuSettings(hideDefaultSystemContextMenuItems: true),
    ),
    onWebViewCreated: (controller) {
      page.web = controller;
      load.awaitReady();
      controller.addJavaScriptHandler(
        handlerName: 'reader',
        callback: onMessage,
      );
    },
    onProgressChanged: (controller, progress) {
      if (load.waiting) load.awaitReady();
    },
    shouldOverrideUrlLoading: (controller, action) async {
      final url = action.request.url?.toString() ?? '';
      // Other URLs than the reader's page open outside the app.
      final ours = server.page(web: web);
      if (url.startsWith('${ours.scheme}://${ours.host}:${ours.port}/') ||
          url.startsWith('blob:') ||
          url.startsWith('about:') ||
          url.startsWith('data:')) {
        return NavigationActionPolicy.ALLOW;
      }
      // A frame's (a video's) is not a link the reader followed.
      final uri = Uri.tryParse(url);
      if (uri != null && action.isForMainFrame && opensOutsideApp(uri)) {
        unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
      }
      return NavigationActionPolicy.CANCEL;
    },
    onConsoleMessage: (controller, message) {
      if (message.messageLevel == ConsoleMessageLevel.ERROR) {
        AppLogger.log(
          'book reader page: ${message.message}',
          logLevel: LogLevel.warning,
        );
      }
    },
    onReceivedError: (controller, request, error) {
      if (request.isForMainFrame ?? true) load.loadFailed(error.description);
    },
    onReceivedHttpError: (controller, request, response) {
      if (request.isForMainFrame ?? true) {
        load.loadFailed('HTTP ${response.statusCode}');
      }
    },
    // The system killed the page to free memory: reload it at the same place.
    onWebContentProcessDidTerminate: load.pageGone,
    onRenderProcessGone: (controller, detail) => load.pageGone(controller),
  );
}
