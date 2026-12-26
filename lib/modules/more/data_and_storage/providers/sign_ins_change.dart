import 'dart:convert';

import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_secrets.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:mangayomi/services/secure_storage.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

/// Kept in the keychain beside the safety copy. Rolling back undoes just this:
/// a token renewed or an account signed in to since stays.
class SignInsChange {
  SignInsChange._(this._changed);

  /// `[before, after]` by the name [_held] gives it, null for nothing.
  final Map<String, dynamic> _changed;

  static String _entry(String copy) => 'sign_ins_${p.basename(copy)}';

  /// Runs [change] and keeps what it did with the safety copy at [copy].
  static Future<void> record(
    String copy,
    Future<void> Function() change,
  ) async {
    final before = await _held();
    try {
      await change();
    } finally {
      final after = await _held();
      final changed = {
        for (final what in {...before.keys, ...after.keys})
          if (!_same(before[what], after[what]))
            what: [before[what], after[what]],
      };
      if (changed.isNotEmpty) {
        try {
          await deviceOnlySecureStorage.write(
            key: _entry(copy),
            value: jsonEncode(changed),
          );
        } catch (e, s) {
          recordError(
            e,
            stack: s,
            source: 'safety_copy_sign_ins',
            level: LogLevel.warning,
          );
        }
      }
    }
  }

  /// What the restore after the safety copy at [copy] changed; null for
  /// nothing.
  static Future<SignInsChange?> of(String copy) async {
    try {
      final kept = await deviceOnlySecureStorage.read(key: _entry(copy));
      return kept == null
          ? null
          : SignInsChange._(jsonDecode(kept) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> forget(String copy) async {
    try {
      await deviceOnlySecureStorage.delete(key: _entry(copy));
    } catch (_) {}
  }

  /// The password backups were encrypted with before the restore, which the
  /// safety copy still is.
  String? get earlierPassword => (_changed[_password] as List?)?[0] as String?;

  /// Puts back what is still as the restore left it.
  Future<void> undo() async {
    final now = await _held();
    final back = {
      for (final MapEntry(key: what, value: change) in _changed.entries)
        if (_still(what, now[what], change[1])) what: change[0],
    };
    for (final MapEntry(key: what, value: before) in back.entries) {
      final name = what.substring(what.indexOf(':') + 1);
      if (what.startsWith(_tracker)) {
        await (before == null
            ? trackRepository.deletePreference(int.parse(name))
            : trackRepository.savePreference(TrackPreference.fromJson(before)));
      } else if (what.startsWith(_cookies)) {
        await settingsRepository.update(
          (s) => s.cookiesList = [
            ...?s.cookiesList?.where((c) => c.host != name),
            for (final cookie in before as List? ?? const [])
              cookie is Map<String, dynamic>
                  ? MCookie.fromJson(cookie)
                  : MCookie(host: name, cookie: cookie as String),
          ],
        );
      } else if (what.startsWith(_key) && name.startsWith(LookupKeys.prefix)) {
        await LookupKeys.set(name, before as String? ?? '');
      }
    }
    if (back.keys.any((what) => what.startsWith(_key + _speech))) {
      final speech = await AzureSpeechSettings.load();
      String part(String name, String here) => back.containsKey('$_key$name')
          ? back['$_key$name'] as String? ?? ''
          : here;
      await AzureSpeechSettings.save(
        AzureSpeechSettings(
          key: part('${_speech}key', speech.key),
          region: part('${_speech}region', speech.region),
        ),
      );
    }
    if (back.containsKey(_password)) {
      final before = back[_password] as String?;
      await (before == null
          ? BackupPasswordStorage.clear()
          : BackupPasswordStorage.save(before));
    }
  }

  static const _tracker = 'tracker:';
  static const _cookies = 'cookies:';
  static const _key = 'key:';
  static const _speech = 'tts_azure_';
  static const _password = 'password';

  static bool _same(Object? a, Object? b) => jsonEncode(a) == jsonEncode(b);

  /// Whether [now] is what the restore left: of a tracker the same account,
  /// whose token may have been renewed.
  static bool _still(String what, Object? now, Object? then) =>
      what.startsWith(_tracker) &&
          now is Map &&
          then is Map &&
          now['username'] != null
      ? now['username'] == then['username']
      : _same(now, then);

  /// The keys and sign-ins this device holds, by name.
  static Future<Map<String, Object>> _held() async {
    final secrets = await BackupSecrets.onThisDevice();
    String? password;
    try {
      password = await BackupPasswordStorage.get();
    } catch (_) {}
    return {
      for (final tracker in secrets.trackers)
        '$_tracker${tracker.syncId}': tracker.toJson(),
      for (final host in {for (final c in secrets.cookies) ?c.host})
        '$_cookies$host': [
          // A string, or all of it where an agent earned it.
          for (final c in secrets.cookies)
            if (c.host == host) ?(c.userAgent == null ? c.cookie : c.toJson()),
        ],
      for (final MapEntry(key: name, :value) in secrets.keys.entries)
        '$_key$name': value,
      _password: ?password,
    };
  }
}
