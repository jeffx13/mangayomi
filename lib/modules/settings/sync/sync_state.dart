import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/settings/sync/providers/sync_connection_status_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/services/sync/sync_failure_text.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// How the sync stands, the first thing its page says.
enum SyncState {
  syncing,
  synced,
  never,

  /// The other device is away, which is no error.
  away,

  /// The host no longer knows this device.
  unpaired,
  failed;

  static SyncState of(
    SyncPreference prefs,
    SyncConnectionStatus status, {
    required bool syncing,
  }) {
    if (syncing) return SyncState.syncing;
    final failure = prefs.failure;
    // What the check of the moment says goes before what the last sync met.
    final open = status != SyncConnectionStatus.connected;
    if (status == SyncConnectionStatus.unauthorized ||
        open && failure == SyncPreference.failureUnpaired) {
      return SyncState.unpaired;
    }
    if (status == SyncConnectionStatus.unreachable ||
        open && failure == SyncPreference.failureAway) {
      return SyncState.away;
    }
    if (failure != null &&
        failure != SyncPreference.failureAway &&
        failure != SyncPreference.failureUnpaired) {
      return SyncState.failed;
    }
    return prefs.lastSync == null ? SyncState.never : SyncState.synced;
  }
}

/// The host's address, as short as it says where it is.
String hostAddressOf(SyncPreference prefs) =>
    Uri.tryParse(prefs.server ?? '')?.authority ?? prefs.server ?? '';

/// The name of what this device syncs with, where it has one: the storage, or
/// what a host calls itself.
String? syncPartner(SyncPreference prefs) => prefs.storage != null
    ? prefs.storage == SyncPreference.googleDrive
          ? 'Google Drive'
          : 'WebDAV'
    : prefs.server == SyncPreference.thisDeviceHost
    ? null
    : prefs.hostName;

/// The storage and where it is; a Drive is at no address of one's own.
String storageLabel(SyncPreference prefs) =>
    prefs.storage == SyncPreference.googleDrive
    ? syncPartner(prefs)!
    : '${syncPartner(prefs)} · ${hostAddressOf(prefs)}';

/// Whom the page says it syncs with.
String syncWithWhom(AppLocalizations l10n, SyncPreference prefs) =>
    prefs.server == SyncPreference.thisDeviceHost
    ? l10n.sync_with_this_device
    : prefs.storage != null
    ? l10n.sync_with_name(storageLabel(prefs))
    : prefs.hostName == null
    ? l10n.sync_with_host(hostAddressOf(prefs))
    : l10n.sync_with_name(prefs.hostName!);

class SyncStateHead extends ConsumerWidget {
  const SyncStateHead({
    super.key,
    required this.state,
    required this.prefs,
    required this.progress,
    required this.onCheck,
  });

  final SyncState state;
  final SyncPreference prefs;
  final SyncProgressState progress;

  /// Looks for the host again.
  final VoidCallback onCheck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final t = context.shiori;
    final last = prefs.lastSync;
    final when = last == null
        ? null
        : dateWithHour('$last', ref: ref, context: context);
    final today =
        last != null &&
        DateUtils.isSameDay(
          DateTime.fromMillisecondsSinceEpoch(last),
          DateTime.now(),
        );
    final withWhom = syncWithWhom(l10n, prefs);
    final storage = prefs.storage != null;
    final before = when == null ? null : l10n.sync_last(when);
    final fraction = progress.fraction;
    final (icon, color, title, lines) = switch (state) {
      SyncState.syncing => (
        Symbols.sync_rounded,
        t.color.fgMuted,
        fraction == null
            ? l10n.sync_progress_indeterminate
            : l10n.sync_progress_percent((fraction * 100).round()),
        [withWhom],
      ),
      SyncState.synced => (
        Symbols.check_circle_rounded,
        t.color.completed.foreground,
        today
            ? l10n.sync_synced_at(dateFormatHour('$last', context))
            : l10n.sync_last(when!),
        [withWhom],
      ),
      SyncState.never => (
        Symbols.schedule_rounded,
        t.color.fgMuted,
        l10n.sync_never,
        [withWhom],
      ),
      SyncState.away => (
        Symbols.cloud_off_rounded,
        t.color.offline.foreground,
        storage ? l10n.storage_away : l10n.sync_away,
        [?before, storage ? l10n.storage_away_help : l10n.sync_away_help],
      ),
      SyncState.unpaired => (
        Symbols.link_off_rounded,
        t.color.error.foreground,
        l10n.sync_unpaired,
        [l10n.sync_status_unauthorized],
      ),
      SyncState.failed => (
        Symbols.error_rounded,
        t.color.error.foreground,
        l10n.sync_failed,
        [syncFailureText(l10n, prefs)!, ?before],
      ),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ShioriSpace.s16,
        ShioriSpace.s24,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s12,
        children: [
          Row(
            spacing: ShioriSpace.s16,
            children: [
              Icon(icon, fill: 1, size: ShioriSpace.s32, color: color),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ShioriSpace.s4,
                  children: [
                    Text(
                      title,
                      style: t.text.section.copyWith(color: t.color.fg),
                    ),
                    for (final line in lines) Text(line, style: t.caption),
                  ],
                ),
              ),
              // A storage is only asked by a sync, which has its own button.
              if (!storage &&
                  (state == SyncState.away || state == SyncState.unpaired))
                IconButton(
                  tooltip: l10n.refresh,
                  icon: const Icon(Symbols.refresh_rounded),
                  onPressed: onCheck,
                ),
            ],
          ),
          if (state == SyncState.syncing) ShioriProgressBar(value: fraction),
        ],
      ),
    );
  }
}
