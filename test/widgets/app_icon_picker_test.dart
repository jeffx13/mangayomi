import 'dart:io';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/settings/appearance/widgets/app_icon_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';

const _channel = MethodChannel('com.kodjodevf.mangayomi.app_icon');

void main() {
  testWidgets('a tap asks for that icon and marks it; a refusal does not', (
    tester,
  ) async {
    final asked = <String>[];
    var refuse = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(_channel, (
      call,
    ) async {
      if (call.method == 'get') return 'blue';
      asked.add(call.arguments as String);
      if (refuse) throw PlatformException(code: 'icon');
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _channel,
        null,
      ),
    );
    await tester.pumpWidget(testApp(const Scaffold(body: AppIconPicker())));
    await tester.pumpAndSettle();
    Matcher marked(bool yes) => isSemantics(isSelected: yes);
    FinderBase<SemanticsNode> icon(String name) => find.semantics.byLabel(name);

    expect(icon('Blue'), marked(true));
    await tester.tap(find.text('Pine'));
    await tester.pumpAndSettle();
    expect(asked, ['pine']);
    expect(icon('Pine'), marked(true));
    expect(icon('Blue'), marked(false));

    refuse = true;
    await tester.tap(find.text('Red'));
    await tester.pumpAndSettle();
    expect(icon('Pine'), marked(true));
    expect(find.text("The icon couldn't be changed"), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  });

  // A file or a name missing shows only on the device, as an icon that will
  // not change or a link that no longer opens.
  test('every icon color is in both platforms, and links stay put', () {
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final activities = RegExp(
      r'<(activity(?:-alias)?)\b.*?</\1>',
      dotAll: true,
    ).allMatches(manifest).map((m) => m.group(0)!).toList();
    final aliases = [
      for (final a in activities)
        if (a.startsWith('<activity-alias')) a,
    ];

    expect(aliases.length, appIconColors.length);
    expect(aliases.where((a) => a.contains('android:enabled="true"')), [
      contains('.LauncherBlue'),
    ]);
    for (final alias in aliases) {
      expect(alias, contains('android.intent.category.LAUNCHER'));
      expect(alias, contains('android.intent.category.LEANBACK_LAUNCHER'));
      expect(alias, isNot(contains('android.intent.action.VIEW')));
    }
    final main = activities.firstWhere((a) => a.contains('".MainActivity"'));
    expect(main, contains('android:host="add-repo"'));
    expect(main, isNot(contains('android.intent.category.LAUNCHER')));

    for (final color in appIconColors) {
      expect(File('assets/app_icons/tabiyomi-$color.png').existsSync(), true);
      final name = 'Launcher${color[0].toUpperCase()}${color.substring(1)}';
      final alias = aliases.singleWhere((a) => a.contains('".$name"'));
      final mipmap = RegExp(r'@mipmap/(\w+)').firstMatch(alias)!.group(1)!;
      for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
        expect(
          File('android/app/src/main/res/mipmap-$density/$mipmap.png')
              .existsSync(),
          true,
          reason: '$mipmap at $density',
        );
      }
      final set = color == 'blue' ? 'AppIcon' : 'AppIcon-$color';
      final folder = 'ios/Runner/Assets.xcassets/$set.appiconset';
      final pictures = RegExp(r'"filename": "([^"]+)"')
          .allMatches(File('$folder/Contents.json').readAsStringSync())
          .map((m) => m.group(1)!)
          .toList();
      expect(pictures.length, greaterThanOrEqualTo(3), reason: set);
      for (final picture in pictures) {
        expect(File('$folder/$picture').existsSync(), true, reason: picture);
      }
      if (color != 'blue') {
        final listed = RegExp(r'ALTERNATE_APPICON_NAMES = "([^"]*)"')
            .allMatches(project);
        expect(listed.length, 3, reason: 'Debug, Release and Profile');
        for (final m in listed) {
          expect(m.group(1)!.split(' '), contains(set));
        }
      }
    }
  });
}
