import 'dart:io';

import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:path/path.dart' as path;

const _subtitleExtensions = {'srt', 'vtt', 'ass', 'ssa', 'sub'};

/// Equal tracks get equal names, so a resumed download finds its files.
List<String> subtitleFileNames(List<Track> tracks) {
  final taken = <String>{};
  return [
    for (final track in tracks)
      () {
        final label = (track.label ?? '')
            .replaceForbiddenCharacters('_')
            .trim();
        final base = label.isEmpty ? 'subtitle' : label;
        final extension = _extensionOf(track.file);
        var name = '$base.$extension';
        for (var n = 2; !taken.add(name.toLowerCase()); n++) {
          name = '$base $n.$extension';
        }
        return name;
      }(),
  ];
}

String _extensionOf(String? url) {
  final uri = Uri.tryParse(url ?? '');
  if (uri == null || !uri.hasScheme) return 'srt';
  final extension = path
      .extension(uri.path)
      .replaceFirst('.', '')
      .toLowerCase();
  return _subtitleExtensions.contains(extension) ? extension : 'srt';
}

/// A subtitle that fails never fails the video; false where one did.
Future<bool> downloadSubtitles(
  List<Track> tracks,
  String directory,
  Future<List<int>> Function(String file) fetch,
  void Function(String message) log,
) async {
  final names = subtitleFileNames(tracks);
  var all = true;
  for (var i = 0; i < tracks.length; i++) {
    final track = tracks[i];
    final file = File(path.join(directory, names[i]));
    // An empty file is a failed fetch's leftover.
    if (file.existsSync() && file.lengthSync() > 0) continue;
    try {
      final bytes = await fetch(track.file ?? '');
      if (bytes.isEmpty) {
        log('Warning: Failed to download subtitle file: ${track.label}');
        all = false;
        continue;
      }
      file.parent.createSync(recursive: true);
      await file.writeAsBytes(bytes);
      log('Subtitle file downloaded: ${track.label}');
    } catch (_) {
      log('Warning: Failed to download subtitle file: ${track.label}');
      all = false;
    }
  }
  return all;
}
