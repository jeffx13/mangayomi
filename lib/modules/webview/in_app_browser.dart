import 'dart:collection';

import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:url_launcher/url_launcher.dart';

class MyInAppBrowser extends InAppBrowser {
  void Function(InAppWebViewController) controller;
  void Function(int) onProgress;
  void Function() onExitCallback;

  /// A page is there, and its cookies saved.
  void Function() onLoaded;
  MyInAppBrowser({
    required this.controller,
    required this.onProgress,
    required this.onExitCallback,
    required this.onLoaded,
    UnmodifiableListView<UserScript>? scripts,
  }) : super(
         webViewEnvironment: webViewEnvironment,
         initialUserScripts: scripts,
       );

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
    if (webViewController case final controller?) {
      await keepSignIn(controller, url.toString());
      onLoaded.call();
    }
  }

  @override
  Future<NavigationActionPolicy> shouldOverrideUrlLoading(navigationAction) =>
      navigationPolicy(navigationAction);
}

/// Gives the app's own requests to the site at [url] the cookies and the stored
/// sign-in of the page on show.
Future<void> keepSignIn(InAppWebViewController controller, String url) async {
  Future<Object?> evaluate(String script) =>
      controller.evaluateJavascript(source: script);
  final ua = await evaluate('navigator.userAgent');
  await MClient.setCookie(url, '${ua ?? ''}', controller);
  await LnReaderPreferences.keepWebStorage(url, evaluate);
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
