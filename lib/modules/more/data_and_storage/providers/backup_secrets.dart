// A new secret is entered here. A locked file carries sign-ins and keys, never
// sync's identity and peers: a copy would make two devices one.
import 'package:mangayomi/services/sync/storage/drive_sign_in.dart';
import 'package:mangayomi/services/sync/storage/storage_sign_in.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/secure_storage.dart';
import 'package:mangayomi/services/subtitles/subtitle_keys.dart';
import 'package:mangayomi/utils/constant.dart';

const _speechKey = 'tts_azure_key';
const _speechRegion = 'tts_azure_region';

/// The keys and sign-ins of a device or of a backup.
class BackupSecrets {
  BackupSecrets({
    this.trackers = const [],
    this.cookies = const [],
    this.keys = const {},
    this.backupPassword,
  });

  static const _storageSignIns = [WebDavSignIn.key, DriveSignIn.key];

  final List<TrackPreference> trackers;
  final List<MCookie> cookies;

  /// By the name each has in the keychain.
  final Map<String, String> keys;

  /// The password the backup was encrypted with, when it says.
  final String? backupPassword;

  static const section = 'signIns';

  /// Says nothing of what it holds: errors and providers quote arguments.
  @override
  String toString() => 'BackupSecrets';

  /// What this device holds. A keychain that cannot be read fails a [strict]
  /// read, so that a backup never leaves keys out without saying so.
  static Future<BackupSecrets> onThisDevice({bool strict = false}) async {
    Future<T?> keychain<T>(Future<T> Function() read) async {
      try {
        return await read();
      } catch (_) {
        if (strict) rethrow;
        return null;
      }
    }

    // By name: a Mac refuses to list what the keychain holds.
    final keys = <String, String>{};
    for (final name in [
      ...LookupKeys.all,
      for (final source in SubtitleKeys.sources) SubtitleKeys.nameOf(source),
    ]) {
      final key = await keychain(() => deviceOnlySecureStorage.read(key: name));
      if (key != null && key.isNotEmpty) keys[name] = key;
    }
    for (final name in _storageSignIns) {
      final signIn = await keychain(
        () => deviceOnlySecureStorage.read(key: name),
      );
      if (signIn != null) keys[name] = signIn;
    }
    final speech = await AzureSpeechSettings.load();
    return BackupSecrets(
      trackers: trackRepository.getAllPreferences(),
      cookies: settingsRepository.currentOrNull?.cookiesList ?? const [],
      keys: {
        ...keys,
        if (speech.key.isNotEmpty) _speechKey: speech.key,
        if (speech.region.isNotEmpty) _speechRegion: speech.region,
      },
    );
  }

  Map<String, dynamic> toJson() => {
    'trackers': [for (final tracker in trackers) tracker.toJson()],
    'cookies': [for (final cookie in cookies) cookie.toJson()],
    'keys': keys,
  };

  /// So that nothing handling the rest sees one. Older backups keep sign-ins
  /// and cookies in their rows.
  static BackupSecrets takeFrom(Map<String, dynamic> backup) {
    final held = backup.remove(section) as Map<String, dynamic>?;
    final password = backup.remove('backupEncryptionPassword') as String?;
    final trackers = [
      ...?backup.remove('trackPreferences') as List?,
      ...?held?['trackers'] as List?,
    ];
    final cookies = [
      for (final row in backup['settings'] as List? ?? const [])
        ...?(row as Map).remove('cookiesList') as List?,
      ...?held?['cookies'] as List?,
    ];
    final keys = held?['keys'] as Map?;
    return BackupSecrets(
      trackers: [
        for (final json in trackers)
          TrackPreference.fromJson(json as Map<String, dynamic>),
      ],
      cookies: [
        for (final json in cookies)
          MCookie.fromJson(json as Map<String, dynamic>),
      ],
      // Only the names a backup carries: a made-up file must not write over
      // this device's sync identity.
      keys: {
        for (final MapEntry(:key as String, :value)
            in keys?.entries ?? const <MapEntry>[])
          if (value is String &&
              value.isNotEmpty &&
              (key.startsWith(LookupKeys.prefix) ||
                  key.startsWith(SubtitleKeys.prefix) ||
                  _storageSignIns.contains(key) ||
                  key == _speechKey ||
                  key == _speechRegion))
            key: value,
      },
      backupPassword: password,
    );
  }

  Iterable<TrackPreference> get _signedIn =>
      trackers.where((t) => t.syncId != null && (t.oAuth?.isNotEmpty ?? false));

  /// A key's service, by the keychain name. A region goes with its key.
  static String? _service(String name) => switch (name) {
    LookupKeys.deepl => 'DeepL',
    LookupKeys.azure => 'Azure Translator',
    LookupKeys.ai => 'AI',
    WebDavSignIn.key => 'WebDAV',
    DriveSignIn.key => 'Google Drive',
    _speechKey => 'Azure Speech',
    _speechRegion => null,
    _ when name.startsWith(SubtitleKeys.prefix) =>
      SubtitleKeys.sources
              .where((s) => SubtitleKeys.nameOf(s) == name)
              .firstOrNull
              ?.label ??
          name.substring(SubtitleKeys.prefix.length),
    // One this version doesn't know goes by its id.
    _ =>
      aiServices.where((s) => LookupKeys.ask(s.id) == name).firstOrNull?.name ??
          name
              .substring(LookupKeys.prefix.length)
              .replaceFirst(RegExp(r'_key$'), ''),
  };

  List<String> get _signInNames => [
    for (final t in _signedIn) trackInfos(t.syncId!).$2,
  ];

  List<String> get _keyNames => [for (final name in keys.keys) ?_service(name)];

  int get _cookieSites => {for (final c in cookies) c.host}.length;

  bool get isEmpty => _signedIn.isEmpty && _keyNames.isEmpty && cookies.isEmpty;

  /// A line each for the sign-ins, the keys and the cookies held.
  List<String> describe(AppLocalizations l10n) {
    final signIns = _signInNames;
    final keys = _keyNames;
    return [
      if (signIns.isNotEmpty)
        l10n.backup_list_line(
          l10n.backup_sign_ins_count(signIns.length),
          signIns.join(', '),
        ),
      if (keys.isNotEmpty)
        l10n.backup_list_line(
          l10n.backup_keys_count(keys.length),
          keys.join(', '),
        ),
      if (_cookieSites > 0) l10n.backup_cookie_sites(_cookieSites),
    ];
  }

  /// What [device] already has with another value than here, by name.
  List<String> differingFrom(BackupSecrets device, AppLocalizations l10n) {
    final theirs = {for (final t in device._signedIn) t.syncId: t.oAuth};
    final sites = {
      for (final cookie in cookies)
        if (device.cookies.any(
          (c) => c.host == cookie.host && c.cookie != cookie.cookie,
        ))
          cookie.host,
    };
    return {
      for (final t in _signedIn)
        if (theirs[t.syncId] != null && theirs[t.syncId] != t.oAuth)
          trackInfos(t.syncId!).$2,
      for (final MapEntry(key: name, :value) in keys.entries)
        if (device.keys[name] != null && device.keys[name] != value)
          _service(name) ?? 'Azure Speech',
      if (sites.isNotEmpty) l10n.backup_cookies_of_sites(sites.length),
    }.toList();
  }

  /// Those of these that [device] has nothing for.
  BackupSecrets missingFrom(BackupSecrets device) {
    final signedIn = {for (final t in device._signedIn) t.syncId};
    final rows = {for (final t in device.trackers) t.syncId};
    final hosts = {for (final c in device.cookies) c.host};
    final hasSpeech = device.keys.containsKey(_speechKey);
    return BackupSecrets(
      trackers: [
        for (final t in trackers)
          if (!signedIn.contains(t.syncId) &&
              ((t.oAuth?.isNotEmpty ?? false) || !rows.contains(t.syncId)))
            t,
      ],
      cookies: [
        for (final c in cookies)
          if (!hosts.contains(c.host)) c,
      ],
      keys: {
        for (final MapEntry(key: name, :value) in keys.entries)
          if (!device.keys.containsKey(name) &&
              !(hasSpeech && name == _speechRegion))
            name: value,
      },
      backupPassword: backupPassword,
    );
  }

  /// Writes all of these to this device, over what differs; false when
  /// something could not be kept.
  Future<bool> apply() async {
    var kept = true;
    if (trackers.isNotEmpty) {
      await trackRepository.putAllPreferences(trackers);
    }
    if (cookies.isNotEmpty) {
      final hosts = {for (final c in cookies) c.host};
      await settingsRepository.update(
        (s) => s.cookiesList = [
          ...?s.cookiesList?.where((c) => !hosts.contains(c.host)),
          ...cookies,
        ],
      );
    }
    for (final MapEntry(key: name, :value) in keys.entries) {
      if (_storageSignIns.contains(name)) {
        await deviceOnlySecureStorage.write(key: name, value: value);
      } else if (name.startsWith(LookupKeys.prefix)) {
        if (!await LookupKeys.set(name, value)) kept = false;
      } else if (SubtitleKeys.sources
              .where((s) => SubtitleKeys.nameOf(s) == name)
              .firstOrNull
          case final source?) {
        if (!await SubtitleKeys.write(source, value)) kept = false;
      }
    }
    if (keys.containsKey(_speechKey) || keys.containsKey(_speechRegion)) {
      final now = await AzureSpeechSettings.load();
      final saved = await AzureSpeechSettings.save(
        AzureSpeechSettings(
          key: keys[_speechKey] ?? now.key,
          region: keys[_speechRegion] ?? now.region,
        ),
      );
      if (!saved) kept = false;
    }
    return kept;
  }
}
