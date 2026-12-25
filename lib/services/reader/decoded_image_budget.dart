import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Releases the least recently used decoded pages beyond a byte budget, or a
/// phone short of memory is killed; their files stay on disk.
class DecodedImageBudget {
  DecodedImageBudget({required this.maxBytes});

  static final DecodedImageBudget instance = DecodedImageBudget(
    maxBytes: isMobile ? mobileBudgetBytes : desktopBudgetBytes,
  );

  /// Tune these to trade scroll-back smoothness against memory.
  static const int mobileBudgetBytes = 128 << 20;
  static const int desktopBudgetBytes = 512 << 20;

  final int maxBytes;

  // Insertion order == recency order (oldest first).
  final LinkedHashMap<Object, _Entry> _entries = LinkedHashMap();
  int _totalBytes = 0;

  int get totalBytes => _totalBytes;
  int get count => _entries.length;

  /// Registers (or re-registers) [owner] as holding [bytes] and marks it most
  /// recently used. Releases older owners while over budget, never [owner].
  void register(Object owner, int bytes, VoidCallback release) {
    final old = _entries.remove(owner);
    if (old != null) _totalBytes -= old.bytes;
    _entries[owner] = _Entry(bytes, release);
    _totalBytes += bytes;
    _trim(keep: owner);
  }

  void touch(Object owner) {
    final entry = _entries.remove(owner);
    if (entry != null) _entries[owner] = entry;
  }

  /// Forgets [owner] (its image was disposed by someone else).
  void unregister(Object owner) {
    final entry = _entries.remove(owner);
    if (entry != null) _totalBytes -= entry.bytes;
  }

  void clear() {
    final entries = _entries.values.toList();
    _entries.clear();
    _totalBytes = 0;
    for (final entry in entries) {
      entry.release();
    }
  }

  void _trim({required Object keep}) {
    while (_totalBytes > maxBytes && _entries.length > 1) {
      final oldestKey = _entries.keys.first;
      if (identical(oldestKey, keep)) break;
      final entry = _entries.remove(oldestKey)!;
      _totalBytes -= entry.bytes;
      entry.release();
    }
  }
}

class _Entry {
  _Entry(this.bytes, this.release);
  final int bytes;
  final VoidCallback release;
}
