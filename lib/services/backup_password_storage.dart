import 'package:mangayomi/services/secure_storage.dart';
import 'package:mangayomi/repositories/backup_password_repository.dart';

/// No OS secure storage (Linux without a keyring): ask before falling back to
/// [BackupPasswordStorage.savePlaintextFallback].
class SecureStorageUnavailableException implements Exception {
  final Object cause;
  SecureStorageUnavailableException(this.cause);

  @override
  String toString() => 'SecureStorageUnavailableException: $cause';
}

/// Plaintext is only ever written by its own call, after the user agreed.
class BackupPasswordStorage {
  BackupPasswordStorage._();

  static const _secureStorage = secureStorage;
  static const _key = 'backup_encryption_password';

  /// Throws [SecureStorageUnavailableException] without secure storage.
  static Future<void> save(String password) async {
    try {
      await _secureStorage.write(key: _key, value: password);
      // Not left in both places.
      await _clearPlaintextFallback();
    } catch (e) {
      throw SecureStorageUnavailableException(e);
    }
  }

  /// Unencrypted, never synced. Only after the user was told and agreed.
  static Future<void> savePlaintextFallback(String password) =>
      backupPasswordRepository.savePlaintextFallback(password);

  /// Secure storage first, then the fallback; null if neither has one.
  static Future<String?> get() async {
    try {
      final fromSecure = await _secureStorage.read(key: _key);
      if (fromSecure != null) return fromSecure;
    } catch (_) {}
    final fallback = await backupPasswordRepository.findPlaintextFallback();
    return fallback?.password;
  }

  /// Clears the password from both secure storage and the plaintext
  /// fallback, if present in either.
  static Future<void> clear() async {
    try {
      await _secureStorage.delete(key: _key);
    } catch (_) {
      // Secure storage may be unavailable; nothing to do.
    }
    await _clearPlaintextFallback();
  }

  static Future<void> _clearPlaintextFallback() =>
      backupPasswordRepository.clearPlaintextFallback();
}
