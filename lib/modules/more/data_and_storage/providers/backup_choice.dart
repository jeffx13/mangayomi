import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_encryption.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Whether a backup made by hand takes the keys and sign-ins, as chosen last;
/// until then where a password is set, or each would first ask for one.
final backupSignInsProvider = NotifierProvider<BackupSignIns, bool>(
  BackupSignIns.new,
);

class BackupSignIns extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.currentOrNull?.backupSignIns ??
        ref.watch(backupEncryptionEnabledProvider);
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((settings) => settings.backupSignIns = value);
  }
}
