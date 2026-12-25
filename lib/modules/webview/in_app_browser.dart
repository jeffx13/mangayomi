import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class MyInAppBrowser extends InAppBrowser {
  BuildContext context;
  void Function(InAppWebViewController) controller;
  void Function(int) onProgress;
  void Function() onExitCallback;

  /// A page is there, and its cookies saved.
  void Function() onLoaded;
  MyInAppBrowser({
    required this.context,
    required this.controller,
    required this.onProgress,
    required this.onExitCallback,
    required this.onLoaded,
  }) : super(webViewEnvironment: webViewEnvironment);

  @override
  Future onBrowserCreated() async {
    controller.call(webViewController!);
  }

  @override
  void onProgressChanged(progress) {
    onProgress.call(progress);
  }

  @override
  void onExit() {
    onExitCallback.call();
  }

  @override
  void onLoadStop(url) async {
    if (webViewController != null) {
      final ua =
          await webViewController!.evaluateJavascript(
            source: "navigator.userAgent",
          ) ??
          "";
      await MClient.setCookie(url.toString(), ua, webViewController);
      onLoaded.call();
    }
  }

  @override
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(navigationAction) =>
      navigationPolicy(navigationAction);
}

/// Hands a link to another app only when the user tapped it; a redirect to an
/// app scheme is cancelled.
Future<NavigationActionPolicy> navigationPolicy(
  NavigationAction navigationAction,
) async {
  final uri = navigationAction.request.url;
  if (uri == null ||
      const [
        "http",
        "https",
        "file",
        "chrome",
        "data",
        "javascript",
        "about",
      ].contains(uri.scheme)) {
    return NavigationActionPolicy.ALLOW;
  }
  // Apple's web views report no gesture; a tapped link is a link activation.
  final tapped =
      navigationAction.hasGesture == true ||
      navigationAction.navigationType == NavigationType.LINK_ACTIVATED;
  if (!tapped) return NavigationActionPolicy.CANCEL;
  return await _launchExternal(uri)
      ? NavigationActionPolicy.CANCEL
      : NavigationActionPolicy.ALLOW;
}

// canLaunchUrl only sees apps declared in the Android manifest's queries.
Future<bool> _launchExternal(Uri uri) async {
  try {
    return await launchUrl(uri);
  } catch (_) {
    return false;
  }
}
