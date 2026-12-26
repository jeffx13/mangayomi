import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/flex_scheme_color_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../support/test_db.dart';

/// Each setter writes the whole Settings row back, and they call into each
/// other: what the last write holds is what survives.
void main() {
  late ProviderContainer container;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() async {
    await openTestDb();
    isar.writeTxnSync(
      () => isar.settings.putSync(
        Settings()
          ..themeIsDark = true
          ..followSystemTheme = false
          ..flexSchemeColorIndex = 3,
      ),
    );
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  Settings stored() => isar.settings.getSync(227)!;

  test('a sync or a restore does not lock an app in use', () async {
    isar.writeTxnSync(
      () => isar.settings.putSync(stored()..appLockEnabled = true),
    );
    container.listen(appUnlockedStateProvider, (_, _) {});
    container.read(appUnlockedStateProvider.notifier).unlock();
    final apply = Provider(invalidateSettingsDerivedProviders);

    container.read(apply);
    await container.pump();

    expect(container.read(appUnlockedStateProvider), isTrue);
  });

  test(
    'the tab bar starts as the device has it, until one is picked',
    () async {
      addTearDown(() {
        debugPlatformOverride = null;
        debugIsTvOverride = null;
      });
      TabBarStyle started(TargetPlatform platform) {
        debugPlatformOverride = platform;
        final fresh = ProviderContainer();
        addTearDown(fresh.dispose);
        return fresh.read(tabBarStyleProvider);
      }

      expect(started(TargetPlatform.iOS), TabBarStyle.glass);
      expect(started(TargetPlatform.android), TabBarStyle.plain);
      expect(started(TargetPlatform.windows), TabBarStyle.plain);

      // Whoever had the floating bar on keeps it.
      await settingsRepository.update((s) => s.useFloatingNavigationBar = true);
      expect(started(TargetPlatform.android), TabBarStyle.glass);
      // A television has its rail.
      debugIsTvOverride = true;
      expect(started(TargetPlatform.android), TabBarStyle.plain);
      debugIsTvOverride = null;

      container.read(tabBarChoiceProvider.notifier).set(TabBarStyle.small);
      await settingsRepository.transaction(() {});
      expect(stored().tabBarStyle, 'small');
      expect(started(TargetPlatform.iOS), TabBarStyle.small);
    },
  );

  test('following the system theme survives the write that turns it on', () async {
    // The system is light and the app is dark, so turning this on has to leave
    // the app light. It does in memory; the question is what reached the row.
    final binding = TestWidgetsFlutterBinding.instance;
    binding.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(binding.platformDispatcher.clearPlatformBrightnessTestValue);

    container.read(followSystemThemeStateProvider.notifier).set(true);
    // set() queues its writes: one queued after them is done when they are.
    await settingsRepository.transaction(() {});

    expect(container.read(themeModeStateProvider), false, reason: 'in memory');
    expect(stored().followSystemTheme, true);
    expect(
      stored().themeIsDark,
      false,
      reason:
          'set() captured the row before setLightTheme wrote to it, so the '
          'stale copy it wrote last puts the app back to dark on next launch',
    );
  });

  group('settingsRepository.update', () {
    test('recreates a missing settings row instead of null-crashing', () async {
      isar.writeTxnSync(isar.settings.clearSync);

      expect(
        container.read(androidProxyServerStateProvider),
        'http://127.0.0.1:8080',
      );

      await settingsRepository.update(
        (settings) => settings.androidProxyServer = 'http://127.0.0.1:9000',
      );

      expect(stored().androidProxyServer, 'http://127.0.0.1:9000');
      expect(stored().id, 227);
    });

    test(
      'keeps a change made after the caller last looked at the row',
      () async {
        // The row is held while something else writes, then written back over
        // it.
        final stale = isar.settings.getSync(227)!;
        isar.writeTxnSync(
          () => isar.settings.putSync(
            isar.settings.getSync(227)!..themeIsDark = false,
          ),
        );

        await settingsRepository.update(
          (settings) => settings.followSystemTheme = true,
        );

        expect(stale.themeIsDark, true, reason: 'the held copy is stale');
        expect(stored().themeIsDark, false, reason: 'the row is not');
        expect(stored().followSystemTheme, true);
      },
    );

    test('stamps updatedAt so a sync sees the change', () async {
      final before = stored().updatedAt ?? 0;

      await settingsRepository.update(
        (settings) => settings.flexSchemeColorIndex = 9,
      );

      expect(stored().flexSchemeColorIndex, 9);
      expect(stored().updatedAt, greaterThan(before));
    });

    // One such switch made all of this device's settings win the next sync.
    test('a change of this device alone is no news for a sync', () async {
      isar.writeTxnSync(() => isar.settings.putSync(stored()..updatedAt = 5));

      await settingsRepository.update(
        (settings) => settings
          ..incognitoMode = true
          ..downloadQueueOrder = [3]
          ..cookiesList = [MCookie(host: 'a', cookie: 'b')],
      );

      expect(stored().incognitoMode, isTrue);
      expect(stored().downloadQueueOrder, [3]);
      expect(stored().updatedAt, 5);
    });
  });

  test(
    'picking a colour scheme does not undo the theme it was picked under',
    () async {
      container.read(themeModeStateProvider.notifier).setLightTheme();
      container.read(flexSchemeColorStateProvider.notifier).setTheme(7);
      // Flush the queued writes fired above before asserting on the row.
      await settingsRepository.transaction(() {});

      expect(stored().flexSchemeColorIndex, 7);
      expect(stored().themeIsDark, false);
    },
  );

  test('a color set takes over from the own color and keeps it', () async {
    final colors = container.read(flexSchemeColorStateProvider.notifier);
    colors.setOwnColor(const Color(0xFFD02020));
    await settingsRepository.transaction(() {});
    final own = container.read(lightThemeProvider).colorScheme.primary;
    colors.setTheme(7);
    await settingsRepository.transaction(() {});

    expect(own, isNot(ThemeAA.schemes[3].light.primary));
    expect(
      container.read(lightThemeProvider).colorScheme.primary,
      ThemeAA.schemes[7].light.primary,
    );
    expect(stored().useThemeSeedColor, isFalse);
    expect(stored().themeSeedColor, 0xFFD02020);
  });

  test('light and dark themes always use their matching palette', () {
    final scheme = ThemeAA.schemes[3];

    // The stored/manual mode is dark, but MaterialApp may still request the
    // light theme when Follow System observes a light platform.
    expect(container.read(themeModeStateProvider), isTrue);
    expect(
      container.read(lightThemeProvider).colorScheme.primary,
      scheme.light.primary,
    );
    expect(
      container.read(darkThemeProvider).colorScheme.primary,
      scheme.dark.primary,
    );
  });
}
