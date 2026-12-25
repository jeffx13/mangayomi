import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/services/secure_storage.dart';

/// In this device's secure storage, never in the options, which backups carry.
abstract final class LookupKeys {
  /// Tells a key in a backup.
  static const prefix = 'book_lookup_';

  static const deepl = 'book_lookup_deepl_key';
  static const azure = 'book_lookup_azure_key';
  static const ai = 'book_lookup_ai_key';

  /// Each service's own, sent nowhere else; "custom" keeps the AI translator's.
  static String ask(String id) => id == 'custom' ? ai : '${prefix}ai_${id}_key';

  static final all = [
    deepl,
    azure,
    for (final s in aiServices)
      if (s.takesKey) ask(s.id),
  ];

  static final _values = <String, String>{};
  static var _loaded = false;

  /// Reads them once; a device without secure storage has none.
  static Future<void> load() async {
    if (_loaded) return;
    var ok = true;
    await Future.wait([
      for (final k in all)
        deviceOnlySecureStorage
            .read(key: k)
            .then(
              (v) => _values[k] ??= v ?? '',
              onError: (Object _) {
                ok = false;
                return '';
              },
            ),
    ]);
    _loaded = ok;
  }

  /// The last value wins, should it change or go while one is being written.
  static Future<bool> _store(String key) async {
    try {
      for (String? stored; stored != get(key);) {
        final value = stored = get(key);
        await deviceOnlySecureStorage.delete(key: key);
        if (value.isNotEmpty) {
          await deviceOnlySecureStorage.write(key: key, value: value);
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static String get(String key) => _values[key] ?? '';

  /// Counts the keys changed, for a card waiting on one.
  static final changed = ValueNotifier(0);

  /// False when the keychain refused it, kept then for this session.
  static Future<bool> set(String key, String value) async {
    final v = value.trim();
    final same = get(key) == v;
    _values[key] = v;
    final stored = await _store(key);
    if (!same) changed.value++;
    return stored;
  }
}
