import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

ThemeData build(
  Brightness brightness, {
  bool tint = false,
  bool pureBlack = false,
  int blendLevel = 10,
  FlexSchemeData? scheme,
  ShioriDensity density = ShioriDensity.phone,
}) {
  final data = scheme ?? FlexColor.schemesList[2];
  return buildShioriTheme(
    brightness: brightness,
    colors: brightness == Brightness.light ? data.light : data.dark,
    tintSurfaces: tint,
    blendLevel: blendLevel,
    density: density,
    pureBlack: pureBlack,
  );
}

/// WCAG relative contrast between two opaque colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('neutral surfaces, the default', () {
    for (final brightness in Brightness.values) {
      test('${brightness.name}: every surface role is the neutral ramp', () {
        final theme = build(brightness);
        final n = ShioriNeutrals.of(brightness);
        final cs = theme.colorScheme;

        expect(theme.scaffoldBackgroundColor, n.ground);
        expect(cs.surface, n.ground);
        expect(cs.surfaceContainer, n.base);
        expect(cs.surfaceContainerHigh, n.high);
        expect(cs.surfaceContainerHighest, n.highest);
        expect(cs.onSurface, n.fg);
        expect(cs.onSurfaceVariant, n.fgMuted);
      });

      test('${brightness.name}: the palette still drives the accent', () {
        final data = FlexColor.schemesList[2];
        final palette = brightness == Brightness.light ? data.light : data.dark;

        expect(build(brightness).colorScheme.primary, palette.primary);
      });

      test(
        '${brightness.name}: the blend level no longer changes anything',
        () {
          expect(
            build(brightness, blendLevel: 40).colorScheme.surfaceContainer,
            build(brightness, blendLevel: 0).colorScheme.surfaceContainer,
          );
        },
      );
    }

    test('two palettes share the same surfaces', () {
      final blue = build(Brightness.dark, scheme: FlexColor.schemesList[2]);
      final red = build(Brightness.dark, scheme: FlexColor.schemesList[0]);

      expect(
        blue.colorScheme.surfaceContainer,
        red.colorScheme.surfaceContainer,
      );
      expect(blue.colorScheme.primary, isNot(red.colorScheme.primary));
    });

    test('pure black takes the ground to black', () {
      final theme = build(Brightness.dark, pureBlack: true);

      expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(theme.colorScheme.surface, const Color(0xFF000000));
    });

    test('pure black does nothing to the light theme', () {
      expect(
        build(Brightness.light, pureBlack: true).scaffoldBackgroundColor,
        ShioriNeutrals.light.ground,
      );
    });
  });

  group('tinted surfaces, the opt-in', () {
    test('surfaces follow the palette again', () {
      final tinted = build(Brightness.dark, tint: true, blendLevel: 30);

      expect(
        tinted.colorScheme.surfaceContainer,
        isNot(ShioriNeutrals.dark.base),
      );
    });

    test('pure black wins over a tint chosen before', () {
      final pure = build(
        Brightness.dark,
        tint: true,
        blendLevel: 40,
        pureBlack: true,
      );

      expect(pure.scaffoldBackgroundColor, const Color(0xFF000000));
      expect(pure.colorScheme.surface, const Color(0xFF000000));
    });

    test('the blend level matters again', () {
      expect(
        build(
          Brightness.dark,
          tint: true,
          blendLevel: 40,
        ).scaffoldBackgroundColor,
        isNot(
          build(
            Brightness.dark,
            tint: true,
            blendLevel: 0,
          ).scaffoldBackgroundColor,
        ),
      );
    });
  });

  group('every theme carries the tokens', () {
    for (final tint in [false, true]) {
      for (final brightness in Brightness.values) {
        test('${brightness.name}, tinted: $tint', () {
          final theme = build(brightness, tint: tint);
          final tokens = theme.extension<ShioriTokens>();

          expect(tokens, isNotNull);
          expect(tokens!.color.ink0, theme.scaffoldBackgroundColor);
          expect(tokens.color.accent, theme.colorScheme.primary);
          expect(theme.textTheme.bodyMedium?.fontFamily, shioriFontFamily);
        });
      }
    }

    test('density scales the type', () {
      final phone = build(Brightness.dark).extension<ShioriTokens>()!;
      final tv = build(
        Brightness.dark,
        density: ShioriDensity.tv,
      ).extension<ShioriTokens>()!;

      expect(tv.text.body.fontSize, greaterThan(phone.text.body.fontSize!));
    });
  });

  group('contrast', () {
    for (final (name, neutrals) in [
      ('light', ShioriNeutrals.light),
      ('dark', ShioriNeutrals.dark),
      ('pure black', ShioriNeutrals.pureBlack),
    ]) {
      test('$name: text reads on every surface it sits on', () {
        for (final surface in [neutrals.ground, neutrals.base, neutrals.high]) {
          expect(contrast(neutrals.fg, surface), greaterThanOrEqualTo(7));
          expect(
            contrast(neutrals.fgMuted, surface),
            greaterThanOrEqualTo(4.5),
            reason: 'secondary text is still body text, so AA applies',
          );
        }
      });
    }

    test('muted words read on the focused row of a television, on every '
        'palette', () {
      for (final brightness in Brightness.values) {
        for (final scheme in FlexColor.schemesList) {
          final theme = build(
            brightness,
            scheme: scheme,
            density: ShioriDensity.tv,
          );
          final focused = Color.alphaBlend(
            theme.colorScheme.primary.withValues(alpha: Alphas.tvFocus),
            theme.scaffoldBackgroundColor,
          );
          expect(
            contrast(theme.colorScheme.onSurfaceVariant, focused),
            greaterThanOrEqualTo(4.5),
            reason: '${scheme.name}, ${brightness.name}',
          );
        }
      }
    });

    test('the label on an accent fill is legible on every palette', () {
      // Black or white, whichever contrasts more with the fill, never falls
      // below 4.58:1, so even small text on an accent clears AA.
      for (final scheme in FlexColor.schemesList) {
        for (final brightness in Brightness.values) {
          final accent = build(brightness, scheme: scheme).colorScheme.primary;
          expect(
            contrast(ShioriColors.onFill(accent), accent),
            greaterThanOrEqualTo(4.5),
            reason: '${scheme.name} ${brightness.name}',
          );
        }
      }
    });

    test('every status pair reads, in both brightnesses', () {
      for (final brightness in Brightness.values) {
        final c = build(brightness).extension<ShioriTokens>()!.color;
        for (final (name, s) in [
          ('offline', c.offline),
          ('completed', c.completed),
          ('newChapter', c.newChapter),
          ('error', c.error),
          ('downloaded', c.downloaded),
        ]) {
          expect(
            contrast(s.foreground, s.background),
            greaterThanOrEqualTo(4.5),
            reason: '$name ${brightness.name}',
          );
        }
      }
    });
  });

  group('shapes come from the tokens', () {
    for (final tint in [false, true]) {
      test('tinted: $tint', () {
        final theme = build(Brightness.dark, tint: tint);

        expect(
          (theme.dialogTheme.shape as RoundedRectangleBorder).borderRadius,
          BorderRadius.circular(ShioriShape.sheet),
        );
        expect(
          (theme.bottomSheetTheme.shape as RoundedRectangleBorder).borderRadius,
          const BorderRadius.vertical(top: Radius.circular(ShioriShape.sheet)),
        );
        // FlexColorScheme leaves the card shape to Material when the radius
        // asked for is Material 3's own default, which is Shiori's too.
        expect(theme.cardTheme.shape, isNull);
      });
    }
  });

  testWidgets('a theme Shiori did not build still yields tokens', (
    tester,
  ) async {
    late ShioriTokens tokens;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.dark),
        home: Builder(
          builder: (context) {
            tokens = context.shiori;
            return const SizedBox();
          },
        ),
      ),
    );
    final scheme = ThemeData(brightness: Brightness.dark).colorScheme;
    expect(tokens.color.accent, scheme.primary);
    expect(tokens.color.fg, scheme.onSurface);
    expect(tokens.density, ShioriDensity.phone);
  });

  group('rows and named styles', () {
    test('pages move on Shiori\'s axis, Apple keeps Cupertino\'s', () {
      final builders = build(Brightness.dark).pageTransitionsTheme.builders;
      for (final platform in TargetPlatform.values) {
        final apple =
            platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
        expect(
          builders[platform],
          apple
              ? isA<CupertinoPageTransitionsBuilder>()
              : isA<ShioriPageTransitionsBuilder>(),
        );
      }
    });

    test('a line in the accent marks the tab shown', () {
      final theme = build(Brightness.dark);
      final tokens = theme.extension<ShioriTokens>()!;
      expect(theme.tabBarTheme.labelColor, tokens.color.fg);
      expect(theme.tabBarTheme.unselectedLabelColor, tokens.color.fgMuted);
      expect(theme.tabBarTheme.dividerColor, Colors.transparent);
      expect(
        theme.tabBarTheme.indicator,
        ShioriTabLine(color: tokens.color.accent),
      );
    });

    test('words are the page\'s own color, a button\'s and a row\'s too', () {
      for (final brightness in Brightness.values) {
        final theme = build(brightness);
        final c = theme.extension<ShioriTokens>()!.color;
        for (final style in [
          theme.textButtonTheme.style,
          theme.outlinedButtonTheme.style,
          theme.elevatedButtonTheme.style,
        ]) {
          expect(style!.foregroundColor!.resolve({}), c.fg);
        }
        final floating = theme.inputDecorationTheme.floatingLabelStyle!;
        Color? label(Set<WidgetState> states) =>
            WidgetStateProperty.resolveAs(floating, states).color;
        expect(label({WidgetState.focused}), c.fg);
        expect(label({}), c.fgMuted);
        expect(label({WidgetState.error}), theme.colorScheme.error);
        expect(theme.listTileTheme.selectedColor, c.fg);
        expect(theme.snackBarTheme.actionTextColor, c.fg);
        final today = theme.datePickerTheme.todayForegroundColor!;
        expect(today.resolve({}), c.fg);
        expect(today.resolve({WidgetState.selected}), c.onAccent);
      }
    });
  });

  group('what is chosen', () {
    /// What is wrong with [c]'s [ShioriColors.chosen], by name.
    Iterable<String> faults(String name, ShioriColors c) sync* {
      for (final (at, ink) in [c.ink0, c.ink1].indexed) {
        final ratio = contrast(c.chosen, ink);
        if (ratio < 1.12) yield '$name on ink$at: $ratio';
      }
      final label = contrast(c.fg, c.chosen);
      if (label < 4.5) yield '$name, its label: $label';
    }

    for (final brightness in Brightness.values) {
      test('${brightness.name}: stands out and reads, on every palette', () {
        final failures = <String>[];
        for (final scheme in FlexColor.schemesList) {
          for (final tint in [false, true]) {
            final theme = build(brightness, scheme: scheme, tint: tint);
            final c = theme.extension<ShioriTokens>()!.color;
            failures.addAll(faults('${scheme.name} (tint $tint)', c));
            // Material's tabs, segments and chips take it from here.
            expect(theme.colorScheme.secondaryContainer, c.chosen);
            expect(theme.colorScheme.onSecondaryContainer, c.fg);
          }
        }
        expect(failures, isEmpty);
      });
    }
  });

  group('over a page with colors of its own', () {
    // The book reader's, and two a reader might mix.
    const pages = {
      'white': (Color(0xFFFFFFFF), Color(0xFF1C1C1E), Color(0xFF1A64C8)),
      'paper': (Color(0xFFF8F1E3), Color(0xFF4F321C), Color(0xFF8A5A2B)),
      'calm': (Color(0xFFF1E5C9), Color(0xFF3B3026), Color(0xFF7A4E1D)),
      'focus': (Color(0xFFFFFCF0), Color(0xFF262626), Color(0xFF2B5D9E)),
      'quiet': (Color(0xFF4A4A4D), Color(0xFFE8E8E8), Color(0xFF9CCAFF)),
      'night': (Color(0xFF000000), Color(0xFFD0D0D0), Color(0xFF64B5FF)),
      'green': (Color(0xFFCCE8CF), Color(0xFF1F2A1F), Color(0xFF1A64C8)),
      'sea': (Color(0xFF10212B), Color(0xFFC7D7DE), Color(0xFF64B5FF)),
    };
    for (final MapEntry(key: name, value: (ground, ink, accent))
        in pages.entries) {
      test('$name: its words read on every surface', () {
        final theme = buildShioriPageTheme(
          ground: ground,
          ink: ink,
          accent: accent,
          density: ShioriDensity.phone,
        );
        final c = theme.extension<ShioriTokens>()!.color;
        expect(c.fg, ink);
        expect(theme.textTheme.bodyMedium!.color, ink);
        for (final on in [c.ink0, c.ink1, c.ink2, c.chosen]) {
          expect(contrast(c.fg, on), greaterThanOrEqualTo(4.5));
        }
        for (final on in [c.ink0, c.ink1, c.ink2]) {
          expect(contrast(c.fgMuted, on), greaterThanOrEqualTo(4.5));
        }
        expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
        for (final on in [c.ink0, c.ink1]) {
          expect(contrast(c.chosen, on), greaterThanOrEqualTo(1.12));
        }
      });
    }
  });

  test('Material text roles take Shiori sizes, scaled by the density', () {
    for (final density in ShioriDensity.values) {
      final theme = build(Brightness.dark, density: density);
      final t = theme.extension<ShioriTokens>()!.text;
      expect(theme.textTheme.bodyLarge!.fontSize, t.body.fontSize);
      expect(theme.textTheme.bodySmall!.fontSize, t.meta.fontSize);
      expect(theme.textTheme.headlineSmall!.fontSize, t.seriesTitle.fontSize);
      expect(theme.appBarTheme.titleTextStyle!.fontSize, t.section.fontSize);
      expect(theme.textTheme.bodyLarge!.fontFamily, shioriFontFamily);
    }
  });

  group('the accent as a mark', () {
    for (final brightness in Brightness.values) {
      test('${brightness.name}: accentInk reads at 4.5:1 on every ink, '
          'on every palette', () {
        final failures = <String>[];
        for (final scheme in FlexColor.schemesList) {
          for (final tint in [false, true]) {
            final c = build(
              brightness,
              scheme: scheme,
              tint: tint,
            ).extension<ShioriTokens>()!.color;
            for (final ink in [c.ink0, c.ink1, c.ink2, c.ink3]) {
              final ratio = contrast(c.accentInk, ink);
              if (ratio < 4.5) {
                failures.add('${scheme.name} (tint $tint): $ratio');
              }
            }
          }
        }
        expect(failures, isEmpty);
      });
    }

    test('an accent that already reads is left alone', () {
      const deep = Color(0xFF1A3A8F);
      expect(ShioriColors.legibleOn(deep, const Color(0xFFFFFFFF)), deep);
    });
  });

  test('the reference scale is the scale with no density', () {
    final phone = build(Brightness.dark).extension<ShioriTokens>()!.text;
    expect(ShioriType.reference.body.fontSize, phone.body.fontSize);
    final tv = build(
      Brightness.dark,
      density: ShioriDensity.tv,
    ).extension<ShioriTokens>()!.text;
    expect(tv.body.fontSize, greaterThan(ShioriType.reference.body.fontSize!));
  });

  group('a chosen font', () {
    final data = FlexColor.schemesList[2];

    for (final tint in [false, true]) {
      for (final brightness in Brightness.values) {
        test('reaches every text style: ${brightness.name}, tinted: $tint', () {
          final theme = buildShioriTheme(
            brightness: brightness,
            colors: brightness == Brightness.light ? data.light : data.dark,
            tintSurfaces: tint,
            blendLevel: 10,
            density: ShioriDensity.phone,
            fontFamily: 'Chosen',
          );
          final t = theme.extension<ShioriTokens>()!.text;

          expect(theme.textTheme.bodyMedium!.fontFamily, 'Chosen');
          expect(theme.appBarTheme.titleTextStyle!.fontFamily, 'Chosen');
          for (final style in [
            t.screenTitle,
            t.seriesTitle,
            t.section,
            t.card,
            t.body,
            t.row,
            t.meta,
            t.badge,
            t.overline,
          ]) {
            expect(style.fontFamily, 'Chosen');
          }
        });
      }
    }

    test('survives a change of density', () {
      final tokens = ShioriTokens(
        color: ShioriColors.fromScheme(build(Brightness.dark).colorScheme),
        density: ShioriDensity.phone,
        fontFamily: 'Chosen',
      ).copyWith(density: ShioriDensity.tv);

      expect(tokens.text.body.fontFamily, 'Chosen');
    });

    test('falls back to the Shiori face when none is chosen', () {
      final t = build(Brightness.dark).extension<ShioriTokens>()!.text;

      expect(t.body.fontFamily, shioriFontFamily);
    });
  });
}
