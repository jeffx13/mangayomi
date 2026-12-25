import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/webview/webview.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('without WebView2 the page opens in the system browser', (
    tester,
  ) async {
    final opened = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        opened.add((call.arguments as Map)['url']);
        return true;
      },
    );
    debugPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugPlatformOverride = null);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const MangaWebView(
                    url: 'https://site.example/x',
                    title: '',
                  ),
                ),
              ),
              child: const Text('go'),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );

    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(opened, ['https://site.example/x']);
    expect(find.byType(MangaWebView), findsNothing);
  });
}
