/// Whether a title is one long strip rather than pages: what decides which
/// default it opens in when no reading mode was picked for it.
library;

import 'package:mangayomi/models/manga.dart';

/// What sources call a comic drawn as one long strip, in genres and types,
/// matched with spaces, hyphens and underscores left out.
final _stripWords = RegExp(
  'webtoon|longstrip|manhwa|manhua|웹툰|条漫|條漫|韩漫|韓漫|长条|長條|'
  'ウェブトゥーン|縦読み|タテ読み|縦スクロール|タテスクロール|'
  'вебтун|манхва|манхуа|маньхуа|เว็บตูน|มังฮวา|มันฮวา|ويبتون|مانهوا',
);
final _separators = RegExp(r'[\s_-]');

bool namesALongStrip(List<String>? genres) =>
    genres?.any(
      (genre) =>
          _stripWords.hasMatch(genre.toLowerCase().replaceAll(_separators, '')),
    ) ??
    false;

/// The titles whose pages showed them to be long strips, now or before.
final _tallTitles = <int>{};

bool isLongStrip(Manga manga) =>
    _tallTitles.contains(manga.id) || namesALongStrip(manga.genre);

void noteLongStrips(Iterable<int> mangaIds) => _tallTitles.addAll(mangaIds);

/// Counts the pages of a chapter far taller than wide: it takes two, as one
/// may be its credits.
class TallPages {
  final _tall = <int>{};

  /// Told the size of page [number] as its file has it; true once it is a
  /// long strip's.
  bool add(int number, double width, double height) {
    if (height > width * 2.3) _tall.add(number);
    return _tall.length >= 2;
  }
}
