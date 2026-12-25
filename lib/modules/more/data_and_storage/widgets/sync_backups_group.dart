import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/services/sync/host_backups.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/memory_probe.dart' show formatBytes;
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shiori/shiori.dart';

/// Nothing without a sync computer.
class SyncBackupsGroup extends ConsumerWidget {
  const SyncBackupsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(synchingProvider(syncId: 1));
    if (prefs.hostFingerprint == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final backups = ref.watch(hostBackupsProvider);
    // The answer just given counts over what the last copy found.
    final keepsNone = switch (backups) {
      AsyncData(:final value) => value == null,
      _ => prefs.hostKeepsNoBackups ?? false,
    };
    return ShioriSettingsGroup(
      title: l10n.sync_backups_title,
      children: [
        ShioriSwitchRow(
          icon: Symbols.cloud_upload_rounded,
          title: l10n.backup_copy_to_sync,
          subtitle: keepsNone
              ? l10n.backup_copy_update_host
              : _lastCopy(context, ref, prefs),
          value: prefs.copyBackups ?? true,
          onChanged: (on) =>
              ref.read(synchingProvider(syncId: 1).notifier).setCopyBackups(on),
        ),
        ...backups.when(
          skipLoadingOnReload: true,
          loading: () => [
            ShioriSettingRow(
              icon: Symbols.cloud_sync_rounded,
              title: l10n.sync_backups_loading,
              trailing: const ShioriLoading.inline(),
            ),
          ],
          error: (_, _) => [
            ShioriSettingRow(
              icon: Symbols.cloud_off_rounded,
              title: l10n.sync_backups_unreachable,
              trailing: IconButton(
                tooltip: l10n.retry,
                icon: const Icon(Symbols.refresh_rounded),
                onPressed: () => ref.invalidate(hostBackupsProvider),
              ),
            ),
          ],
          data: (files) => [
            if (files != null && files.isEmpty)
              ShioriSettingRow(
                icon: Symbols.cloud_rounded,
                title: l10n.sync_backups_none,
              ),
            for (final (:backup, :yours) in files ?? const <HostBackup>[])
              ShioriSettingRow(
                icon: Symbols.folder_zip_rounded,
                title: yours
                    ? l10n.sync_backups_this_device(backup.deviceName)
                    : backup.deviceName,
                subtitle: _about(context, ref, backup),
                trailing: const Icon(Symbols.download_rounded),
                onTap: () => _restore(context, ref, backup),
              ),
          ],
        ),
      ],
    );
  }

  /// What became of the last copy, and why no more follow.
  String _lastCopy(BuildContext context, WidgetRef ref, SyncPreference prefs) {
    final l10n = context.l10n;
    final last = switch (prefs) {
      SyncPreference(backupLimit: final limit?) => l10n.backup_copy_too_large(
        formatBytes(limit),
      ),
      SyncPreference(backupCopiedAt: final at?) => l10n.backup_copy_last(
        dateWithHour('$at', ref: ref, context: context),
        formatBytes(prefs.backupCopiedSize ?? 0),
      ),
      _ => null,
    };
    if (ref.watch(backupFrequencyStateProvider) != 0) {
      return last ?? l10n.backup_copy_never;
    }
    return [l10n.backup_copy_needs_auto, ?last].join('\n');
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    KeptBackup backup,
  ) async {
    File? file;
    try {
      final post = await ref.read(hostPostProvider.future);
      final into = Directory(
        p.join((await getTemporaryDirectory()).path, 'sync_backups'),
      );
      if (post == null || !context.mounted) return;
      file = await showDialog<File>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _Download(post, backup, into),
      );
      if (file == null || !context.mounted) return;
      await restoreBackupFile(context, ref, file.path);
    } catch (error, stack) {
      toastError(error, stack: stack, source: 'sync_backup');
    } finally {
      // It holds a library: not left lying about.
      await file?.delete().then((_) {}, onError: (_) {});
    }
  }
}

/// When [backup] was made and how large it is.
String _about(BuildContext context, WidgetRef ref, KeptBackup backup) =>
    '${dateWithHour('${backup.madeAt}', ref: ref, context: context)} · '
    '${formatBytes(backup.size)}';

/// Fetches a backup, showing how far it has got; answers the file, or null
/// when cancelled or failed.
class _Download extends ConsumerStatefulWidget {
  const _Download(this.post, this.backup, this.into);

  final SyncPost post;
  final KeptBackup backup;
  final Directory into;

  @override
  ConsumerState<_Download> createState() => _DownloadState();
}

class _DownloadState extends ConsumerState<_Download> {
  var _received = 0;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
  }

  Future<void> _fetch() async {
    File? file;
    try {
      file = await downloadHostBackup(
        widget.post,
        widget.backup,
        widget.into,
        onProgress: (received) {
          if (!_closed && mounted) setState(() => _received = received);
        },
        cancelled: () => _closed || !mounted,
      );
    } on BackupGone {
      if (!_closed && mounted) {
        ref.invalidate(hostBackupsProvider);
        botToast(context.l10n.sync_backups_gone);
      }
    } catch (error, stack) {
      if (!_closed && mounted) {
        toastError(
          error,
          stack: stack,
          source: 'sync_backup',
          message: localizedMessage(
            (l10n) => l10n.sync_backups_download_failed(
              errorToastMessage(error, maxLength: 120),
            ),
          ),
        );
      }
    }
    _close(file);
  }

  /// Once: the dialog lingers while it fades, and a second pop would take the
  /// page with it.
  void _close([File? file]) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.pop(context, file);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = widget.backup.size;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: ShioriDialog(
        title: l10n.sync_backups_downloading,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ShioriSpace.s12,
          children: [
            Text(
              '${widget.backup.deviceName}\n'
              '${_about(context, ref, widget.backup)}',
            ),
            ShioriProgressBar(value: _received / size),
            Text(
              l10n.sync_backups_download_progress(
                formatBytes(_received),
                formatBytes(size),
              ),
            ),
          ],
        ),
        actions: [ShioriButton.quiet(label: l10n.cancel, onPressed: _close)],
      ),
    );
  }
}
