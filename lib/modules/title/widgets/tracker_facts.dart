import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/title/widgets/related_format.dart';

final _saysFilm = RegExp(
  r'\b(?:movie|film)\b|剧场版|劇場版|电影|電影',
  caseSensitive: false,
);

/// What a tracker says of an entry, in words.
extension TrackerFacts on TrackSearch {
  /// AniList also lists films made for the web, as a series of one.
  bool get _isFilm =>
      '$format$publishingType'.toUpperCase().contains('MOVIE') ||
      totalChapter == 1 && names.followedBy([?title]).any(_saysFilm.hasMatch);

  String? get year => RegExp('^[0-9]{4}').stringMatch(startDate ?? '');

  String kind(AppLocalizations l10n) =>
      formatInWords(l10n, _isFilm ? 'MOVIE' : format ?? publishingType ?? '');

  String? length(AppLocalizations l10n, ItemType itemType) {
    final all = totalChapter ?? 0;
    final out = aired ?? 0;
    return switch (itemType) {
      ItemType.anime when _isFilm => null,
      ItemType.anime when out > 0 && out < all => l10n.tracker_aired_of(
        out,
        all,
      ),
      ItemType.anime when all > 0 || out > 0 => l10n.n_episodes(
        all > 0 ? all : out,
      ),
      _ when all > 0 => l10n.n_chapters(all),
      _ => null,
    };
  }

  String? state(AppLocalizations l10n, ItemType itemType) =>
      switch ((publishingStatus ?? '').toLowerCase().replaceAll('_', ' ')) {
        'finished' || 'finished airing' || 'ended' => l10n.tracker_finished,
        'currently airing' || 'airing' => l10n.tracker_airing,
        'releasing' when itemType == ItemType.anime => l10n.tracker_airing,
        'releasing' ||
        'currently publishing' ||
        'returning series' => l10n.ongoing,
        'hiatus' || 'on hiatus' => l10n.on_hiatus,
        'cancelled' || 'canceled' || 'discontinued' => l10n.canceled,
        'not yet released' ||
        'not yet aired' ||
        'not yet published' => l10n.tracker_not_out,
        _ => null,
      };

  String facts(AppLocalizations l10n, ItemType itemType) => [
    ?year,
    kind(l10n),
    ?length(l10n, itemType),
    ?state(l10n, itemType),
  ].where((fact) => fact.isNotEmpty).join(' · ');
}

/// What [season] is called beside the show's own name.
String seasonLabel(AppLocalizations l10n, ListedSeason season) =>
    switch (season.season) {
      null => season.name,
      final number => l10n.watch_order_season(number),
    };
