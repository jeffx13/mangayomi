import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/headers.dart';

/// [clearPendingChanges] drops the unsent sync changes: only for a restore that
/// replaces the whole library, else this device's deletions are lost.
void invalidateCommonRestoreState(Ref ref, {bool clearPendingChanges = true}) {
  if (clearPendingChanges) {
    changedPartRepository.clearAll();
  }
  invalidateSettingsDerivedProviders(ref);
  forgetSourceHeaders();
  ref.read(routerCurrentLocationStateProvider.notifier).refresh();
}
