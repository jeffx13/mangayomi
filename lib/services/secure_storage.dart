import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The OS secure storage every secret of the app goes through.
///
/// On macOS it uses the login keychain: the data protection keychain, the
/// package's default, needs an app signed with a team and a keychain access
/// group, which the macOS builds are not, and refuses them with -34018.
const secureStorage = FlutterSecureStorage(
  mOptions: MacOsOptions(usesDataProtectionKeychain: false),
);

/// [secureStorage] for secrets that must not leave the device: on iOS and
/// macOS the keychain keeps them out of device backups and restores. An item
/// written under another accessibility is still read, but only rewritten
/// (delete, then write) takes this one.
const deviceOnlySecureStorage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  ),
  mOptions: MacOsOptions(
    usesDataProtectionKeychain: false,
    accessibility: KeychainAccessibility.unlocked_this_device,
  ),
);
