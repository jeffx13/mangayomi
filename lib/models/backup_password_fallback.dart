import 'package:isar_community/isar.dart';
part 'backup_password_fallback.g.dart';

/// The backup password where no secure storage works (Linux without a keyring),
/// stored unencrypted on request. Apart from [Settings], which syncs.
@collection
@Name("BackupPasswordFallback")
class BackupPasswordFallback {
  Id id = 0;

  String? password;
}
