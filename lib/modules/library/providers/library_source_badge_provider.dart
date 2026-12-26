import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Off by default: covers already carry several badges.
final librarySourceBadgeProvider = NotifierProvider<LibrarySourceBadge, bool>(
  LibrarySourceBadge.new,
);

class LibrarySourceBadge extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showSourceBadge ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showSourceBadge = value);
  }
}
