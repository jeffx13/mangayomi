import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_choice.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_encryption.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/backup_encryption_password_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/backup_password_storage.dart';

class CreateBackup extends ConsumerStatefulWidget {
  const CreateBackup({super.key});

  @override
  ConsumerState<CreateBackup> createState() => _CreateBackupState();
}

class _CreateBackupState extends ConsumerState<CreateBackup> {
  Future<void> _create() async {
    final signIns = ref.read(backupSignInsProvider);
    String? password;
    if (signIns) {
      // Keys and sign-ins only go into a locked file.
      final offerStored =
          ref.read(backupEncryptionEnabledProvider) &&
          await BackupPasswordStorage.get() != null;
      if (!mounted) return;
      final lock = await showBackupLockDialog(
        context,
        offerStored: offerStored,
      );
      if (lock == null || !mounted) return;
      password = lock.password;
    }
    final String? result;
    if (isIOS) {
      result = (await StorageProvider().getIosBackupDirectory())!.path;
    } else {
      result = await FilePicker.getDirectoryPath(
        linuxOptions: const LinuxOptions(lockParentWindow: true),
      );
    }
    if (result == null || !mounted) return;
    await createBackup(
      ProviderScope.containerOf(context, listen: false),
      path: result,
      context: context,
      signIns: signIns,
      password: password,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final encrypted = ref.watch(backupEncryptionEnabledProvider);
    final signIns = ref.watch(backupSignInsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.create_backup)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          ShioriSettingsGroup(
            footer: signIns
                ? l10n.backup_keys_locked_note
                : encrypted
                ? null
                : l10n.backup_source_accounts_info,
            children: [
              ShioriSwitchRow(
                icon: Symbols.key_rounded,
                title: l10n.backup_keys_and_sign_ins,
                subtitle: l10n.backup_keys_and_sign_ins_info,
                value: signIns,
                onChanged: ref.read(backupSignInsProvider.notifier).set,
              ),
            ],
          ),
        ],
      ),
      // The one action of the screen, in reach without scrolling to the end.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(ShioriSpace.s16),
          child: ShioriButton(
            expand: true,
            icon: Symbols.save_rounded,
            label: l10n.create,
            onPressed: _create,
          ),
        ),
      ),
    );
  }
}
