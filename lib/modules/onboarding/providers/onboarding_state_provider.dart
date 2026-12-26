import 'package:flutter/foundation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'onboarding_state_provider.g.dart';

/// Null means never answered: a user with a repository counts as done, and so
/// does a debug build, which is installed over and over.
@riverpod
class OnboardingCompletedState extends _$OnboardingCompletedState {
  // Not rebuilt with the settings row: repositories a restore or a first sync
  // brings would take the welcome away in the middle of it.
  @override
  bool build() {
    final settings = settingsRepository.current;
    final completed = settings.onboardingCompleted;
    if (completed != null) return completed;
    if (kDebugMode) return true;
    return (settings.mangaExtensionsRepo?.isNotEmpty ?? false) ||
        (settings.animeExtensionsRepo?.isNotEmpty ?? false) ||
        (settings.novelExtensionsRepo?.isNotEmpty ?? false);
  }

  void complete() => _set(true);

  /// False, not null: null answers done for anyone who has a repository.
  void showAgain() => _set(false);

  void _set(bool value) {
    state = value;
    settingsRepository.update((s) => s.onboardingCompleted = value);
  }
}
