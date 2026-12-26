import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';

/// Why the last sync of [prefs] did not go through, in words; null where it did.
String? syncFailureText(AppLocalizations l10n, SyncPreference prefs) {
  final failure = prefs.failure;
  if (failure == null) return null;
  String? after(String kind) =>
      failure.startsWith(kind) ? failure.substring(kind.length) : null;
  if (after(SyncPreference.failureStorage) case final problem?) {
    return storageProblemText(l10n, problem);
  }
  if (after(SyncPreference.failureRefused) case final what?) {
    return l10n.sync_refused(what);
  }
  return switch (failure) {
    SyncPreference.failureAway =>
      prefs.storage != null ? l10n.storage_away : l10n.device_sync_unreachable,
    SyncPreference.failureUnpaired => l10n.sync_pair_again,
    _ => failure,
  };
}
