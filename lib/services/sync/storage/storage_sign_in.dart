// The sign-in to a storage, and the name this device's files go by in one.
import 'dart:convert';
import 'dart:math';

import 'package:mangayomi/services/secure_storage.dart';

class WebDavSignIn {
  const WebDavSignIn({
    required this.address,
    required this.user,
    required this.password,
    this.basic = false,
  });

  /// Its name in the keychain, under which a locked backup carries it.
  static const key = 'sync_webdav';

  final String address;
  final String user;
  final String password;

  /// The server takes basic sign-in: it goes with the first try.
  final bool basic;

  static Future<WebDavSignIn?> load() async {
    final stored = await deviceOnlySecureStorage.read(key: key);
    if (stored == null) return null;
    final json = jsonDecode(stored) as Map<String, dynamic>;
    return WebDavSignIn(
      address: json['address'] as String,
      user: json['user'] as String,
      password: json['password'] as String,
      basic: json['basic'] == true,
    );
  }

  Future<void> save() => deviceOnlySecureStorage.write(
    key: key,
    value: jsonEncode({
      'address': address,
      'user': user,
      'password': password,
      'basic': basic,
    }),
  );
}

const _deviceKey = 'sync_storage_device';

/// 16 hex digits of this device's own, made the first time. Kept out of
/// device backups: two devices under one name would write over each other.
Future<String> storageDeviceId([Random? random]) async {
  final stored = await deviceOnlySecureStorage.read(key: _deviceKey);
  if (stored != null) return stored;
  random ??= Random.secure();
  final id = [
    for (var i = 0; i < 8; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
  await deviceOnlySecureStorage.write(key: _deviceKey, value: id);
  return id;
}
