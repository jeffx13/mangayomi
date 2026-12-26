import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// A book reader's sections aren't chapters to count.
bool isBookTitle(Manga manga) =>
    (manga.isLocalArchive ?? false) && manga.itemType == ItemType.novel;

/// For a book the share not yet read, else the unread chapters.
int unreadAmount(Manga manga, Settings settings) {
  if (!isBookTitle(manga)) return manga.unreadChaptersCount(settings);
  final read = bookPercentRead(manga.chapters);
  return read == null ? 0 : 100 - read;
}

/// Read to the end, and not being read again.
bool isBookFinished(Iterable<Chapter> sections) =>
    sections.isNotEmpty &&
    sections.every((s) => (s.isRead ?? false) && (s.position ?? '').isEmpty);

/// 0 to 100, every volume counting the same; null without sections.
int? bookPercentRead(Iterable<Chapter> sections) {
  if (sections.isEmpty) return null;
  final volumes = sections.groupListsBy((s) => s.archivePath ?? '').values;
  final total = volumes.map(_volumeFraction).sum;
  return (total / volumes.length * 100).floor();
}

/// A volume read before the reader saved a position counts its sections.
double _volumeFraction(List<Chapter> sections) {
  if (isBookFinished(sections)) return 1;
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
