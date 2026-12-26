import 'dart:io';

import 'package:collection/collection.dart' show compareNatural;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/audio_tags.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';

/// Whether [manga] is a title of one's own made of audio files, shown by
/// lengths, files and chapters rather than episodes.
bool isAudioTitle(Manga manga) {
  if (manga.itemType != ItemType.anime || manga.isLocalArchive != true) {
    return false;
  }
  final chapters = manga.chapters;
  return chapters.isNotEmpty &&
      chapters.every((c) => isAudioFile(c.archivePath ?? ''));
}

typedef AudioFile = ({String path, AudioTags tags});

/// The album every one of the files at [paths] says it belongs to, or null.
Future<String?> sharedAlbum(List<String> paths) async {
  String? album;
  for (final path in paths) {
    final said = (await readAudioTags(File(path), picture: false)).album;
    if (said == null || (album != null && said != album)) return null;
    album = said;
  }
  return album;
}

/// A file on its own ([loose]) gives its title, a folder the album all its
/// files share.
({String? name, String? author, String? description}) describeAudio(
  List<AudioFile> files, {
  required bool loose,
}) {
  final first = files.first.tags;
  final album = files.every((f) => f.tags.album == first.album)
      ? first.album
      : null;
  return (
    name: loose
        ? first.title ?? first.album
        : album ?? (files.length == 1 ? first.title : null),
    author: first.albumArtist ?? first.artist,
    description: first.description,
  );
}

/// The order to listen to [files] in: by disc and track when every file has a
/// track number, else by name, numbers in it counted as numbers.
List<AudioFile> listeningOrder(Iterable<AudioFile> files) {
  final list = files.toList();
  final numbered = list.every((f) => f.tags.track != null);
  return list..sort((a, b) {
    if (numbered) {
      final disc = (a.tags.disc ?? 1).compareTo(b.tags.disc ?? 1);
      if (disc != 0) return disc;
      final track = a.tags.track!.compareTo(b.tags.track!);
      if (track != 0) return track;
    }
    return compareNatural(a.path.toLowerCase(), b.path.toLowerCase());
  });
}
