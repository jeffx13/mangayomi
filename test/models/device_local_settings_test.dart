import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/device_local_settings.dart';

void main() {
  final other = Settings()
    ..updatedAt = 50
    ..hwdecMode = 'videotoolbox'
    ..downloadQueuePaused = true
    ..booksFolderName = 'Books'
    ..readerOrientation = 2
    ..appUiScale = 1.5
    ..chapterNumberDisplayMangaIds = [7]
    ..pipOnLeave = false
    ..appLockEnabled = false
    ..secureScreen = 0
    ..backupEncryptionEnabled = true
    ..autoBackupLocation = r'D:\Backups'
    ..downloadOnlyOnWifi = false
    ..doHEnabled = true
    ..skipReadChapters = true;
  final mine = Settings()
    ..id = 227
    ..hwdecMode = 'auto'
    ..downloadQueuePaused = false
    ..booksFolderName = 'local'
    ..readerOrientation = 0
    ..appUiScale = 1.0
    ..chapterNumberDisplayMangaIds = [1]
    ..pipOnLeave = true
    ..appLockEnabled = true
    ..secureScreen = 1
    ..backupEncryptionEnabled = false
    ..autoBackupLocation = '/backups'
    ..downloadOnlyOnWifi = true
    ..doHEnabled = false
    ..skipReadChapters = false;

  test('sync keeps this device values and takes shared preferences', () {
    final result = keepLocalSettings(other, mine, syncLocalSettingsKeys);
    expect(result.id, 227);
    expect(result.updatedAt, 50);
    expect(result.hwdecMode, 'auto');
    expect(result.downloadQueuePaused, false);
    expect(result.booksFolderName, 'local');
    expect(result.readerOrientation, 0);
    expect(result.appUiScale, 1.0);
    expect(result.chapterNumberDisplayMangaIds, [1]);
    expect(result.pipOnLeave, true);
    expect(result.downloadOnlyOnWifi, true);
    expect(result.doHEnabled, false);
    expect(result.skipReadChapters, true);
  });

  test('another device cannot switch the lock or backup setup', () {
    for (final keys in [syncLocalSettingsKeys, deviceLocalSettingsKeys]) {
      final result = keepLocalSettings(other, mine, keys);
      expect(result.appLockEnabled, true);
      expect(result.secureScreen, 1);
      expect(result.backupEncryptionEnabled, false);
      expect(result.autoBackupLocation, '/backups');
    }
  });

  test('a restore keeps this device but takes the backup title lists and '
      'connection', () {
    final result = keepLocalSettings(other, mine, deviceLocalSettingsKeys);
    expect(result.hwdecMode, 'auto');
    expect(result.downloadQueuePaused, false);
    expect(result.chapterNumberDisplayMangaIds, [7]);
    expect(result.downloadOnlyOnWifi, false);
    expect(result.doHEnabled, true);
  });

  test("what the player remembers stays this device's", () {
    final pulled = Settings()
      ..playerVolume = 80
      ..playerBrightness = 80
      ..playerVideoFit = 'cover'
      ..playerVideoFilters = [80];
    final here = Settings()
      ..playerVolume = 20
      ..playerBrightness = 20
      ..playerVideoFit = 'contain'
      ..playerVideoFilters = [20];
    final result = keepLocalSettings(pulled, here, deviceLocalSettingsKeys);
    expect(result.playerVolume, 20);
    expect(result.playerBrightness, 20);
    expect(result.playerVideoFit, 'contain');
    expect(result.playerVideoFilters, [20]);
  });

  test('the old floating switch comes back with a restore, not a sync', () {
    final old = Settings()..useFloatingNavigationBar = true;
    final here = Settings()..tabBarStyle = 'small';
    final restored = keepLocalSettings(old, here, deviceLocalSettingsKeys);
    expect(restored.useFloatingNavigationBar, isTrue);
    expect(restored.tabBarStyle, 'small');
    final synced = keepLocalSettings(old, here, syncLocalSettingsKeys);
    expect(synced.useFloatingNavigationBar, isFalse);
  });

  test('every key names a serialized setting', () {
    final json = Settings().toJson();
    for (final key in syncLocalSettingsKeys) {
      expect(json.containsKey(key), isTrue, reason: key);
    }
    expect(deviceLocalSettingsKeys, containsAll(newInstallKeys));
  });
}
