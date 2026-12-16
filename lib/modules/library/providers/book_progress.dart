import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Whether [manga] is a book read in a book reader, whose sections aren't
/// chapters to count.
bool isBookTitle(Manga manga) =>
    (manga.isLocalArchive ?? false) && manga.itemType == ItemType.novel;

/// What is left to read of [manga], for the unread filter and sort: for a
/// book the share not yet read, else the unread chapters.
int unreadAmount(Manga manga, Settings settings) {
  if (!isBookTitle(manga)) return manga.unreadChaptersCount(settings);
  final read = bookPercentRead(manga.chapters);
  return read == null ? 0 : 100 - read;
}

/// How many parts [manga] has for the total sort: a book's volumes, else its
/// chapters.
int titleSize(Manga manga) => isBookTitle(manga)
    ? manga.chapters.map((c) => c.archivePath ?? '').toSet().length
    : manga.chapters.length;

/// When the newest of [chapters] came out, whatever their order; 0 when no
/// date is known.
int newestUpload(Iterable<Chapter> chapters) =>
    chapters.map((c) => int.tryParse(c.dateUpload ?? '') ?? 0).maxOrNull ?? 0;

/// How much of a book is read, 0 to 100, every volume (the sections of one
/// file) counting the same. Null without sections.
int? bookPercentRead(Iterable<Chapter> sections) {
  if (sections.isEmpty) return null;
  final volumes = sections.groupListsBy((s) => s.archivePath ?? '').values;
  final total = volumes.map(_volumeFraction).sum;
  return (total / volumes.length * 100).floor();
}

/// All of a volume once every section is read, else the fraction before the
/// position the book reader last saved; for a volume only read before that,
/// the sections read and the part of each one started.
double _volumeFraction(List<Chapter> sections) {
  if (sections.every((s) => s.isRead ?? false)) return 1;
  final latest = sections
      .where((s) => (s.position ?? '').isNotEmpty)
      .sortedBy<num>((s) => s.updatedAt ?? 0)
      .lastOrNull;
  if (latest != null) {
    try {
      if (jsonDecode(latest.position!) case {'f': final num f}) {
        return f.clamp(0, 1).toDouble();
      }
    } on FormatException {
      // Not a position the book reader saved.
    }
  }
  // Each section counts the same, whatever its length.
  var read = 0.0;
  for (final section in sections) {
    final at = section.lastPageRead;
    read += (section.isRead ?? false)
        ? 1
        // "1" means marked unread (start over), not a section read to the end.
        : at == '1'
        ? 0
        : (double.tryParse(at ?? '') ?? 0).clamp(0.0, 1.0);
  }
  return read / sections.length;
}
