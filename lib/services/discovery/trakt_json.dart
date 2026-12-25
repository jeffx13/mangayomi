import 'package:mangayomi/services/discovery/trakt_models.dart';

/// Reads what Trakt answers with; rows that are not what they should be are
/// null.
TraktRootMedia? traktMediaOfRow(
  Map<String, dynamic> row,
  TraktMediaType expectedType,
) {
  final declared = _mediaType(traktString(row['type']));
  if (declared != null && declared != expectedType) return null;
  return traktMediaOf(traktPayload(row, expectedType), expectedType);
}

Map<String, dynamic>? traktPayload(
  Map<String, dynamic> row,
  TraktMediaType type,
) {
  return traktObject(row[type.apiName]) ?? row;
}

TraktRootMedia? traktMediaOf(Map<String, dynamic>? json, TraktMediaType type) {
  if (json == null) return null;
  final title = traktString(json['title']);
  if (title == null) return null;
  return TraktRootMedia(
    type: type,
    title: title,
    originalTitle: traktString(json['original_title']),
    year: traktInt(json['year']),
    ids: TraktIds.fromJson(json['ids']),
    overview: traktString(json['overview']),
    rating: traktDouble(json['rating']),
    posterUrl: _firstImage(json['images'], 'poster'),
    genres: (json['genres'] as List?)?.whereType<String>().toList() ?? const [],
  );
}

TraktListItem? traktListItem(
  Map<String, dynamic> row, {
  required int fallbackRank,
}) {
  final type = _listItemType(row);
  if (type == null) return null;
  final json = traktObject(row[type.apiName]);
  if (json == null) return null;
  final parentJson = traktObject(row['show']) ?? traktObject(json['show']);
  final parentShow = traktMediaOf(parentJson, TraktMediaType.show);
  final rank = traktInt(row['rank']) ?? fallbackRank;

  switch (type) {
    case TraktMediaType.movie:
    case TraktMediaType.show:
      final media = traktMediaOf(json, type);
      if (media == null) return null;
      return TraktListItem(
        rank: rank,
        type: type,
        title: media.title,
        year: media.year,
        ids: media.ids,
        media: media,
      );
    case TraktMediaType.season:
      final number = traktInt(json['number']);
      if (number == null) return null;
      return TraktListItem(
        rank: rank,
        type: type,
        title: traktString(json['title']) ?? 'Season $number',
        ids: TraktIds.fromJson(json['ids']),
        parentShow: parentShow,
        seasonNumber: number,
      );
    case TraktMediaType.episode:
      final season = traktInt(json['season']);
      final number = traktInt(json['number']);
      if (season == null || number == null) return null;
      return TraktListItem(
        rank: rank,
        type: type,
        title: traktString(json['title']) ?? 'S${season}E$number',
        ids: TraktIds.fromJson(json['ids']),
        parentShow: parentShow,
        seasonNumber: season,
        episodeNumber: number,
      );
  }
}

TraktSeason? traktSeason(Map<String, dynamic> json, TraktRootMedia show) {
  final number = traktInt(json['number']);
  if (number == null) return null;
  return TraktSeason(
    number: number,
    title: traktString(json['title']),
    overview: traktString(json['overview']),
    episodeCount: traktInt(json['episode_count']),
    rating: traktDouble(json['rating']),
    firstAired: DateTime.tryParse(traktString(json['first_aired']) ?? ''),
    ids: TraktIds.fromJson(json['ids']),
    show: show,
  );
}

TraktMediaType? _listItemType(Map<String, dynamic> json) {
  // Season and episode rows also carry a `show` object identifying their
  // parent, so inspect the concrete child keys before the parent key.
  for (final type in const [
    TraktMediaType.episode,
    TraktMediaType.season,
    TraktMediaType.movie,
    TraktMediaType.show,
  ]) {
    if (json[type.apiName] is Map) return type;
  }
  return _mediaType(traktString(json['type']));
}

TraktMediaType? _mediaType(String? value) {
  for (final type in TraktMediaType.values) {
    if (type.apiName == value) return type;
  }
  return null;
}

Map<String, dynamic>? traktObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  return null;
}

String? traktString(Object? value) {
  final string = value?.toString().trim();
  return string == null || string.isEmpty || string == 'null' ? null : string;
}

int? traktInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

double? traktDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

String? _firstImage(Object? images, String key) {
  final value = traktObject(images)?[key];
  if (value is String) return _absoluteImage(traktString(value));
  if (value is List) {
    return _absoluteImage(value.whereType<String>().firstOrNull);
  }
  return null;
}

String? _absoluteImage(String? value) {
  if (value == null) return null;
  if (value.startsWith('//')) return 'https:$value';
  if (!value.contains('://')) return 'https://$value';
  return value;
}
