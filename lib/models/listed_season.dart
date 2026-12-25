import 'dart:convert';
import 'dart:math';

import 'package:mangayomi/models/tracker_ids.dart';

/// One of the entries that AniList and MyAnimeList list a show as, whose
/// episodes the title here counts on through.
class ListedSeason {
  const ListedSeason({
    this.aniListId,
    this.malId,
    required this.name,
    this.season,
    required this.begins,
    this.episodes,
    this.byHand = false,
  });

  final int? aniListId;
  final int? malId;

  /// What it is called beside the show's own name.
  final String name;

  /// Where its name is no more than its number.
  final int? season;

  /// The title's number of its first episode, which was set [byHand] or counted.
  final int begins;

  /// Null where nobody knows yet.
  final int? episodes;
  final bool byHand;

  int? idOn(int? syncId) => syncId == trackersByName['anilist']
      ? aniListId
      : syncId == trackersByName['mal']
      ? malId
      : null;

  bool isEntry(int? syncId, int? mediaId) =>
      mediaId != null && idOn(syncId) == mediaId;

  /// With another entry on the tracker [syncId].
  ListedSeason withEntry(int syncId, int mediaId, int? episodes) {
    final aniList = syncId == trackersByName['anilist'];
    return ListedSeason(
      aniListId: aniList ? mediaId : aniListId,
      malId: aniList ? malId : mediaId,
      name: name,
      season: season,
      begins: begins,
      episodes: (episodes ?? 0) > 0 ? episodes : this.episodes,
      byHand: byHand,
    );
  }

  ListedSeason beginningAt(int number, {bool byHand = false}) => ListedSeason(
    aniListId: aniListId,
    malId: malId,
    name: name,
    season: season,
    begins: number,
    episodes: episodes,
    byHand: byHand,
  );

  static List<ListedSeason> decode(String? kept) => [
    if (kept != null)
      for (final json in (jsonDecode(kept) as List).cast<Map>())
        ListedSeason(
          aniListId: json['id'] as int?,
          malId: json['mal'] as int?,
          name: json['name'] as String,
          season: json['s'] as int?,
          begins: json['at'] as int,
          episodes: json['n'] as int?,
          byHand: json['set'] == true,
        ),
  ];

  static String? encode(List<ListedSeason> seasons) => seasons.isEmpty
      ? null
      : jsonEncode([
          for (final season in seasons)
            {
              'id': ?season.aniListId,
              'mal': ?season.malId,
              'name': season.name,
              's': ?season.season,
              'at': season.begins,
              'n': ?season.episodes,
              if (season.byHand) 'set': true,
            },
        ]);
}

extension ListedSeasons on List<ListedSeason> {
  /// The place of the season with the title's episode [number]; -1 where that is
  /// before all of them.
  int placeOf(num number) =>
      lastIndexWhere((season) => season.begins <= number);

  /// With the season at [place] set by hand to begin at [number], and all
  /// after it following from it.
  List<ListedSeason> beginningAt(int place, int number) {
    final shift = number - this[place].begins;
    final moved = [
      ...take(place),
      this[place].beginningAt(number, byHand: true),
    ];
    for (final season in skip(place + 1)) {
      final before = moved.last;
      final follows = switch (before.episodes) {
        final episodes? => before.begins + episodes,
        null => season.begins + shift,
      };
      moved.add(
        season.byHand && season.begins > before.begins
            ? season
            : season.beginningAt(max(follows, before.begins + 1)),
      );
    }
    return moved;
  }

  /// The title's number of the last episode of the season at [place]; null
  /// where nobody knows it.
  int? endOf(int place) {
    final end = switch (this[place].episodes) {
      final episodes? => this[place].begins + episodes - 1,
      null => null,
    };
    if (place + 1 == length) return end;
    final next = this[place + 1].begins - 1;
    return end == null || end > next ? next : end;
  }
}
