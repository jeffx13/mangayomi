import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/settings/general/providers/doh_provider_notifier.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/router/router.dart';

/// Invalidates UI and cache state across the app after a database restoration.
///
/// [clearPendingChanges] drops the unsent sync changes, which only a restore
/// that replaces the whole library can do: any other keeps this device's
/// pending deletions.
void invalidateCommonRestoreState(Ref ref, {bool clearPendingChanges = true}) {
  if (clearPendingChanges) {
    ref.read(synchingProvider(syncId: 1).notifier).clearAllChangedParts(true);
  }
  invalidateSettingsDerivedProviders(ref);
  ref.invalidate(doHProviderStateProvider);
  ref.read(routerCurrentLocationStateProvider.notifier).refresh();
}
