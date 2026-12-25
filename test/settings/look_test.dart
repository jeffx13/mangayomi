import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Brightness, Color, HSVColor;
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/color_sets.dart';
import 'package:mangayomi/providers/flex_scheme_color_state_provider.dart';
import 'package:mangayomi/utils/cover_color.dart';
import 'package:shiori/shiori.dart';

void main() {
  test('a new install and a backup without the fields look alike', () {
    final fresh = Settings();
    final old = Settings().toJson()
      ..remove('colorSet')
      ..remove('flexSchemeColorIndex')
      ..remove('followSystemTheme')
      ..remove('themeIsDark')
      ..remove('pureBlackDarkMode')
      ..remove('useThemeSeedColor')
      ..remove('accentFromCovers');

    for (final settings in [fresh, Settings.fromJson(old)]) {
      expect(ThemeAA.schemes[settings.flexSchemeColorIndex!].name, 'Tabiyomi');
      expect(settings.followSystemTheme, isTrue);
      expect(settings.themeIsDark, isFalse);
      expect(settings.pureBlackDarkMode, isFalse);
      expect(settings.useThemeSeedColor, isFalse);
      expect(settings.accentFromCovers, isTrue);
    }
  });

  test('mangayomi gets a set it has, and what is picked there counts', () {
    int? read(Map<String, dynamic> json) =>
        Settings.fromJson(json).flexSchemeColorIndex;
    final json = Settings(flexSchemeColorIndex: 69).toJson();
    expect(json['flexSchemeColorIndex'], 2);
    expect(read(json), 69);
    expect(read({...json, 'flexSchemeColorIndex': 8}), 8);
    expect(read(Settings(flexSchemeColorIndex: 2).toJson()), 2);
    // Its backups, with its default and with another set.
    json.remove('colorSet');
    expect(read(json), defaultSchemeIndex);
    expect(read({...json, 'flexSchemeColorIndex': 8}), 8);
  });

  test('a set of a newer version shows the default', () {
    expect(ThemeAA.of((index: 9999, own: null)).name, 'Tabiyomi');
  });

  // Every set the app adds, and own colors at the ends of what can be picked.
  final sets = {
    for (final set in appColorSets) set.name: set,
    for (final (name, color) in const [
      ('pale yellow', Color(0xFFFFF59D)),
      ('navy', Color(0xFF0B1030)),
      ('gray', Color(0xFF808080)),
      ('white', Color(0xFFFFFFFF)),
      ('black', Color(0xFF000000)),
    ])
      name: ownColorScheme(color),
  };

  for (final MapEntry(key: name, value: set) in sets.entries) {
    test('$name is readable in light and dark', () {
      for (final brightness in Brightness.values) {
        for (final tinted in [false, true]) {
          final theme = buildShioriTheme(
            brightness: brightness,
            colors: brightness == Brightness.light ? set.light : set.dark,
            tintSurfaces: tinted,
            blendLevel: 10,
            density: ShioriDensity.phone,
          );
          final c = theme.extension<ShioriTokens>()!.color;
          final pairs = {
            'the label of a Material button': (
              theme.colorScheme.onPrimary,
              theme.colorScheme.primary,
            ),
            'a Material text button': (
              theme.textButtonTheme.style!.foregroundColor!.resolve({})!,
              c.ink0,
            ),
            for (final (i, ground) in [
              c.ink0,
              c.ink1,
              c.ink2,
              c.ink3,
            ].indexed) ...{
              'text on ink$i': (c.fg, ground),
              'accent text on ink$i': (c.accentInk, ground),
            },
            'on a button': (c.onAccent, c.accent),
            'on a container': (
              theme.colorScheme.onPrimaryContainer,
              theme.colorScheme.primaryContainer,
            ),
          };
          for (final MapEntry(key: what, value: (ink, ground))
              in pairs.entries) {
            expect(
              ShioriColors.contrast(ink, ground),
              greaterThanOrEqualTo(4.5),
              reason: '$what, ${brightness.name}, tinted: $tinted',
            );
          }
        }
      }
    });
  }

  test('an accent recolors the buttons and leaves the page as it was', () {
    for (final tinted in [false, true]) {
      for (final brightness in Brightness.values) {
        final set = appColorSets.first;
        final other = ownColorScheme(const Color(0xFFD02020));
        build(bool accented) => buildShioriTheme(
          brightness: brightness,
          colors: brightness == Brightness.light ? set.light : set.dark,
          accent: !accented
              ? null
              : brightness == Brightness.light
              ? other.light
              : other.dark,
          tintSurfaces: tinted,
          blendLevel: 20,
          density: ShioriDensity.phone,
        );
        final app = build(false), page = build(true);
        final before = app.extension<ShioriTokens>()!.color;
        final after = page.extension<ShioriTokens>()!.color;

        expect(after.accent, isNot(before.accent));
        expect(HSVColor.fromColor(after.accent).hue, closeTo(0, 25));
        expect(page.scaffoldBackgroundColor, app.scaffoldBackgroundColor);
        expect(
          [after.ink0, after.ink1, after.ink2, after.ink3, after.fg],
          [before.ink0, before.ink1, before.ink2, before.ink3, before.fg],
          reason: '${brightness.name}, tinted: $tinted',
        );
      }
    }
  });

  group('the color of a cover', () {
    Uint8List picture(List<(int, int, int, int)> areas) => Uint8List.fromList([
      for (final (r, g, b, pixels) in areas)
        for (var i = 0; i < pixels; i++) ...[r, g, b, 255],
    ]);

    test('is the hue its colorful pixels share most', () {
      final color = dominantColor(
        picture([(240, 240, 240, 500), (30, 60, 200, 300), (200, 40, 30, 100)]),
      )!;

      expect(HSVColor.fromColor(color).hue, closeTo(229, 5));
    });

    test('is none for a gray, sepia or all but gray cover', () {
      expect(dominantColor(picture([(20, 20, 20, 400)])), isNull);
      expect(dominantColor(picture([(128, 126, 122, 400)])), isNull);
      expect(dominantColor(picture([(190, 170, 150, 400)])), isNull);
      expect(
        dominantColor(picture([(250, 250, 250, 980), (220, 20, 20, 20)])),
        isNull,
      );
    });
  });
}
