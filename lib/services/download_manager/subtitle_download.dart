import 'dart:io';

import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:path/path.dart' as path;

const _subtitleExtensions = {'srt', 'vtt', 'ass', 'ssa', 'sub'};

/// The file name for each of [tracks]: the label with forbidden characters
/// replaced, the extension of its URL (else `srt`), and a number after the
/// first of equal names. The same tracks always get the same names, so a
/// resumed download finds the files it already has.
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

/// Saves [tracks] into [directory], skipping files already there. [fetch]
/// returns a track's bytes, or null when it has none. Subtitles are optional:
/// a track that fails is logged through [log] and never fails the video.
Future<void> downloadSubtitles(
  List<Track> tracks,
  String directory,
  Future<List<int>?> Function(Track track) fetch,
  void Function(String message) log,
) async {
  final names = subtitleFileNames(tracks);
  for (var i = 0; i < tracks.length; i++) {
    final track = tracks[i];
    final file = File(path.join(directory, names[i]));
    // An empty file is a failed fetch's leftover.
    if (file.existsSync() && file.lengthSync() > 0) continue;
    try {
      final bytes = await fetch(track);
      if (bytes == null || bytes.isEmpty) {
        log('Warning: Failed to download subtitle file: ${track.label}');
        continue;
      }
      file.parent.createSync(recursive: true);
      await file.writeAsBytes(bytes);
      log('Subtitle file downloaded: ${track.label}');
    } catch (_) {
      log('Warning: Failed to download subtitle file: ${track.label}');
    }
  }
}
