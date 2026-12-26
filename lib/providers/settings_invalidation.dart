import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Watched by every provider that keeps a value of the Settings row, so one
/// invalidation rebuilds them all after a sync or a restore replaced the row.
final settingsRowProvider = Provider<Object>((ref) => Object());

void invalidateSettingsDerivedProviders(Ref ref) =>
    ref.invalidate(settingsRowProvider);
