import 'package:flutter/widgets.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'theme_mode_state_provider.g.dart';

@riverpod
class ThemeModeState extends _$ThemeModeState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.themeIsDark!;
  }

  void setTheme(Brightness brightness) {
    if (brightness == Brightness.light) {
      setLightTheme();
    } else {
      setDarkTheme();
    }
  }

  void setLightTheme() => _applyTheme(false);
  void setDarkTheme() => _applyTheme(true);

  void _applyTheme(bool isDark) {
    state = isDark;
    settingsRepository.update((s) => s.themeIsDark = isDark);
  }
}

@riverpod
class FollowSystemThemeState extends _$FollowSystemThemeState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.followSystemTheme ?? true;
  }

  void set(bool value) {
    state = value;
    // The app's own setting takes the device's brightness either way, so
    // switching this off changes nothing on screen.
    ref
        .read(themeModeStateProvider.notifier)
        .setTheme(
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
        );
    // After the setter above: it writes the same row and would undo this.
    settingsRepository.update((s) => s.followSystemTheme = value);
  }
}
