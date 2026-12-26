import 'dart:async';

// ignore: implementation_imports
import 'package:desktop_webview_window/src/native_transport.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/webview/linux_webview.dart';
import 'package:material_ui/material_ui.dart';

/// The window plugin with its window not yet made.
class _Plugin extends NativeTransport {
  _Plugin() : super.testing();

  final calls = <String>[];
  final made = Completer<Map<Object?, Object?>>();

  @override
  Future<T?> invoke<T>(String method, [Object? arguments]) async {
    calls.add(method);
    return method == 'create' ? await made.future as T : null;
  }
}

void main() {
  test('a page left while its window is made closes the window', () async {
    final plugin = _Plugin();
    NativeTransport.debugOverride = plugin;
    addTearDown(() => NativeTransport.debugOverride = null);
    final view = LinuxWebView(
      onNavigation: (_) {},
      onUrl: (_) {},
      onClosed: () {},
      onGiven: (_) {},
    );

    final opening = view.open(
      'https://site.example/',
      title: '',
      size: const Size(800, 600),
    );
    view.close();
    plugin.made.complete({'id': 1});
    await opening;

    expect(plugin.calls, ['create', 'close']);
  });
}
