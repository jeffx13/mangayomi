import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'accent_from_covers_state_provider.g.dart';

/// Whether a title's page takes its buttons and links from its cover.
@riverpod
class AccentFromCoversState extends _$AccentFromCoversState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.accentFromCovers ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.accentFromCovers = value);
  }
}
