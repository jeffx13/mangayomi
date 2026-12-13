import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:path/path.dart' as p;

Future<void> setupMpvConfig() async {
  try {
    final provider = StorageProvider();
    final dir = await provider.getMpvDirectory();
    final mpvFile = File(p.join(dir!.path, 'mpv.conf'));
    final inputFile = File(p.join(dir.path, 'input.conf'));
    final filesMissing =
        !(await mpvFile.exists()) && !(await inputFile.exists());
    if (filesMissing) {
      final bytes = await rootBundle.load("assets/mangayomi_mpv.zip");
      final archive = ZipDecoder().decodeBytes(bytes.buffer.asUint8List());
      final shadersDir = Directory(p.join(dir.path, 'shaders'));
      final scriptsDir = Directory(p.join(dir.path, 'scripts'));
      await Future.wait([
        shadersDir.create(recursive: true),
        scriptsDir.create(recursive: true),
      ]);

      final List<Future> writes = [];
      for (final file in archive.files) {
        final name = file.name;
        if (name == "mpv.conf") {
          writes.add(mpvFile.writeAsBytes(file.content));
        } else if (name == "input.conf") {
          writes.add(inputFile.writeAsBytes(file.content));
        } else if (name.startsWith("shaders/") && name.endsWith(".glsl")) {
          final shaderFile = File(p.join(shadersDir.path, p.basename(name)));
          writes.add(shaderFile.writeAsBytes(file.content));
        } else if (name.startsWith("scripts/") &&
            (name.endsWith(".js") || name.endsWith(".lua"))) {
          final scriptFile = File(p.join(scriptsDir.path, p.basename(name)));
          writes.add(scriptFile.writeAsBytes(file.content));
        }
      }
      await Future.wait(writes);
    }
  } catch (e) {
    // Best-effort: on Android the mpv config dir is in shared storage, which
    // may not be writable until the all-files permission is granted, and that
    // is asked for lazily. Setup is retried on a later launch.
    if (kDebugMode) debugPrint('mpv config setup skipped: $e');
  }
}
