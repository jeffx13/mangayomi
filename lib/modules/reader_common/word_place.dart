/// Where in a chapter a word was found, as a saved word keeps it: a book's
/// CFI, the page of a manga or the time in a video.
library;

import 'package:mangayomi/models/manga.dart';

const _page = 'page:', _time = 'time:';

/// The page [index], counted from 0, of a manga's chapter.
String placeOfPage(int index) => '$_page$index';

int? pageOfPlace(String? place) => place != null && place.startsWith(_page)
    ? int.tryParse(place.substring(_page.length))
    : null;

String placeOfTime(Duration at) => '$_time${at.inMilliseconds}';

Duration? timeOfPlace(String? place) =>
    switch (place != null && place.startsWith(_time)
    ? int.tryParse(place.substring(_time.length))
    : null) {
      final ms? => Duration(milliseconds: ms),
      null => null,
    };

/// The kind of title a word with [place] was found in.
ItemType kindOfPlace(String? place) => pageOfPlace(place) != null
    ? ItemType.manga
    : timeOfPlace(place) != null
    ? ItemType.anime
    : ItemType.novel;

/// Where the reader or player opened next begins, instead of where one left
/// off. Whoever opens it clears it afterwards.
({int chapterId, String place})? pendingPlace;

/// The chapter tapped inside a file of sound: the file, and where it starts
/// playing. Unlike [pendingPlace] it is not a look, and playback counts.
(int, Duration)? tappedPlace;

/// [pendingPlace] for the chapter being opened, once.
String? takePendingPlace(int? chapterId) {
  final pending = pendingPlace;
  if (pending == null || pending.chapterId != chapterId) return null;
  pendingPlace = null;
  return pending.place;
}
