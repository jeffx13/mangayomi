import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Without a name of its own the app would share its items: on macOS with the
/// whole login keychain, on iOS with its App ID's apps.
const _service = 'app.tabiyomi';

/// The macOS builds are unsigned, which the data protection keychain refuses
/// (-34018), so macOS uses the login keychain.
const secureStorage = FlutterSecureStorage(
  iOptions: IOSOptions(accountName: _service),
  mOptions: MacOsOptions(
    accountName: _service,
    usesDataProtectionKeychain: false,
  ),
);

/// Kept out of backups on iOS and macOS. An item saved otherwise takes this
/// only once deleted and written again.
const deviceOnlySecureStorage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accountName: _service,
    accessibility: KeychainAccessibility.unlocked_this_device,
  ),
  mOptions: MacOsOptions(
    accountName: _service,
    usesDataProtectionKeychain: false,
    accessibility: KeychainAccessibility.unlocked_this_device,
  ),
);
