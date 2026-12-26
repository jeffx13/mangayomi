/// Video files of the person's own that are played where they lie and not
/// added: a title outside the library holds them for the player, and with them
/// the place each was left at. It is in no list, backup or sync, and leaves
/// nothing in History.
library;

import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:path/path.dart' as p;

/// How many files' places are remembered.
const _remembered = 50;

bool isOpenedVideo(Manga? manga) => manga?.source == openedVideoSource;

/// [path] is a file's path, or a `content:` address on Android.
typedef VideoFile = ({String name, String path, int size});

/// A file moved or copied keeps its place.
String _identity(VideoFile file) => '${file.name}/${file.size}';

/// The show a file's name says it is of, without a release's brackets and
/// without the episode's number.
String videoSeriesName(String fileName) {
  final base = p.basenameWithoutExtension(fileName);
  final name = base
      .replaceAll(RegExp(r'\[[^\]]*\]|【[^】]*】|\([^)]*\)'), ' ')
      .replaceFirst(
        RegExp(
          r'(\s*-\s*\d+(v\d)?|[\s._]+(S\d+\s*)?E[Pp]?\d+|\s*第\s*\d+\s*[集话話])\s*$',
        ),
        '',
      )
      .replaceAll(RegExp(r'[._]|\s+'), ' ')
      .trim();
  return name.isEmpty ? base : name;
}

/// Makes [files] ready to play, one after the other, and gives the first.
Future<Chapter> keepOpenedVideos(List<VideoFile> files) async {
  final before = [
    for (final manga in mangaRepository.getLocalArchive())
      if (isOpenedVideo(manga)) manga,
  ]..sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
  // The latest watched of one file wins.
  final places = [
    for (final manga in before) ...chapterRepository.getAllByMangaId(manga.id),
  ]..sort((a, b) => (a.updatedAt ?? 0).compareTo(b.updatedAt ?? 0));
  final placeOf = {for (final chapter in places) chapter.url: chapter};

  final now = DateTime.now().millisecondsSinceEpoch;
  final manga = Manga(
    source: openedVideoSource,
    author: '',
    artist: '',
    itemType: ItemType.anime,
    genre: [],
    imageUrl: '',
    lang: '',
    link: '',
    name: videoSeriesName(files.first.name),
    dateAdded: now,
    lastUpdate: now,
    updatedAt: now,
    status: Status.unknown,
    description: '',
    isLocalArchive: true,
    sourceId: null,
  );
  late Chapter first;
  await mangaRepository.writeTransaction(() {
    mangaRepository.putSync(manga);
    // The newest comes first in a title's list, so it is stored last.
    for (final file in files.reversed) {
      final left = placeOf[_identity(file)];
      first = Chapter(
        mangaId: manga.id,
        name: p.basenameWithoutExtension(file.name),
        url: _identity(file),
        archivePath: file.path,
        lastPageRead: left?.lastPageRead,
        duration: left?.duration,
        updatedAt: now,
      )..manga.value = manga;
      chapterRepository.putSync(first);
      first.manga.saveSync();
    }
  });

  final opened = {for (final file in files) _identity(file)};
  var held = files.length;
  await mangaRepository.forgetHere([
    for (final old in before)
      if (chapterRepository.getAllByMangaId(old.id) case final chapters
          when chapters.every((c) => opened.contains(c.url)) ||
              (held += chapters.length) > _remembered)
        old,
  ]);
  return first;
}

const _subtitleEndings = {'.srt', '.ass', '.ssa', '.vtt'};

/// The subtitle files beside the video at [path] that have its name, where the
/// folder can be read.
List<Track> subtitlesBeside(String path) {
  final name = p.basenameWithoutExtension(path);
  try {
    return [
      for (final file in Directory(p.dirname(path)).listSync())
        if (file is File &&
            _subtitleEndings.contains(p.extension(file.path).toLowerCase()))
          if (p.basenameWithoutExtension(file.path) case final own
              when own == name || own.startsWith('$name.'))
            Track(
              file: file.uri.toString(),
              label: own == name ? own : own.substring(name.length + 1),
            ),
    ]..sort((a, b) => a.label!.compareTo(b.label!));
  } on FileSystemException {
    return const [];
  }
}
