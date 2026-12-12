import 'package:flutter/services.dart';

/// Pictures saved to Photos on iOS (ios/Runner/AppDelegate.swift), with
/// add-only access.
abstract final class SavedPhotos {
  static const _channel = MethodChannel('com.kodjodevf.mangayomi.photos');

  /// 'saved', 'denied' when Photos access was refused, or 'failed'.
  static Future<String> save(Uint8List bytes) async {
    try {
      return await _channel.invokeMethod<String>('save', bytes) ?? 'failed';
    } catch (_) {
      return 'failed';
    }
  }
}
