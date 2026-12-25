import 'package:flutter/services.dart';

class ApkInstaller {
  static const _platform = MethodChannel('com.kodjodevf.mangayomi.apk_install');
  static Future<void> installApk(String filePath) async {
    await _platform.invokeMethod('installApk', {'filePath': filePath});
  }
}
