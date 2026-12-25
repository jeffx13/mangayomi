import 'package:collection/collection.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/services/releases/title_outlook.dart';

const _waitedDays = 3;

/// The one whose day and time are over and that is not here, waited for three
/// days at most, or until the one after it is due. Never a guess.
Release? awaitedRelease(Manga manga, {required bool web, DateTime? now}) {
  if ((manga.isLocalArchive ?? false) || manga.source == 'local') return null;
  // Without a day that is known there is only a guess, which takes working out.
  if (manga.releasePlan == null &&
      manga.nextUpdate == null &&
      !(web &&
          (airingStore.peek(manga)?.show != null ||
              (bangumiStore.peek(manga)?.isNotEmpty ?? false)))) {
    return null;
  }
  now ??= DateTime.now();
  final today = dayNumber(now);
  final outlook = outlookOfTitle(
    manga,
    web: web,
    from: dateOfDay(today - _waitedDays),
  );
  final came = outlook.history.days.lastOrNull ?? 0;
  // A database's are told apart from what is here by their number, so one is
  // still waited for where the source put up the one before on its day or later.
  final counted = outlook.history.newest != null;
  return outlook.ahead.lastWhereOrNull((release) {
    final day = dayNumber(release.at);
    final over = release.timed
        ? !release.at.isAfter(now!) &&
              now.difference(release.at) < const Duration(days: _waitedDays)
        : day < today && today - day <= _waitedDays;
    return over &&
        switch (release.by) {
          ReleaseWord.guess => false,
          ReleaseWord.bangumi || ReleaseWord.aniList => counted || day > came,
          ReleaseWord.person || ReleaseWord.source => day > came,
        };
  });
}

/// A stated day that is over, which a source stops naming while it is still
/// waited for.
int? stillStated(int? stated, {DateTime? now}) {
  if (stated == null) return null;
  final days =
      dayNumber(now ?? DateTime.now()) -
      dayNumber(DateTime.fromMillisecondsSinceEpoch(stated));
  return days > 0 && days <= _waitedDays ? stated : null;
}
