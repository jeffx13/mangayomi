import 'package:desktop_webview_window/desktop_webview_window.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/webview/linux_webview.dart';

WebviewCookie _cookie(String name, String domain) => WebviewCookie(
  name: name,
  value: '1',
  domain: domain,
  path: '/',
  expires: null,
  secure: false,
  httpOnly: false,
  sessionOnly: false,
);

void main() {
  test("only the page's own cookies are kept from the window's", () {
    final cookies = [
      _cookie('parent', '.site.example'),
      _cookie('own', 'www.site.example'),
      _cookie('sibling', 'cdn.site.example'),
      _cookie('lookalike', 'evilsite.example'),
      _cookie('elsewhere', '.accounts.example'),
    ];

    expect(cookiesForHost(cookies, 'www.site.example'), 'parent=1;own=1');
  });
}
