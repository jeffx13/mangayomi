import 'package:mangayomi/models/track.dart';

/// Milliseconds of an AniList fuzzy date, 0 when the entry has none.
int parseAnilistDate(Map<String, dynamic> json, String dateKey) {
  try {
    final date = json[dateKey];
    return DateTime(
      date['year'],
      date['month'],
      date['day'],
    ).millisecondsSinceEpoch;
  } catch (_) {
    return 0;
  }
}

/// The fuzzy date AniList takes; null fields clear it. Nothing, 0 and a 1970
/// date all mean no date.
Map<String, dynamic> anilistFuzzyDate(int? dateValue) {
  final date = dateValue == null || dateValue <= 0
      ? null
      : DateTime.fromMillisecondsSinceEpoch(dateValue);
  if (date == null || date.year <= 1970) {
    return {"year": null, "month": null, "day": null};
  }
  return {"year": date.year, "month": date.month, "day": date.day};
}

/// What an entry of AniList's status [status] is here.
TrackStatus trackStatusOfAnilist(String status, bool isManga) {
  return switch (status) {
    "CURRENT" => isManga ? TrackStatus.reading : TrackStatus.watching,
    "COMPLETED" => TrackStatus.completed,
    "PAUSED" => TrackStatus.onHold,
    "DROPPED" => TrackStatus.dropped,
    "PLANNING" => isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
    _ => isManga ? TrackStatus.reReading : TrackStatus.reWatching,
  };
}

String anilistStatusOf(TrackStatus status, bool isManga) {
  return switch (status) {
    TrackStatus.reading when isManga => "CURRENT",
    TrackStatus.watching when !isManga => "CURRENT",
    TrackStatus.completed => "COMPLETED",
    TrackStatus.onHold => "PAUSED",
    TrackStatus.dropped => "DROPPED",
    TrackStatus.planToRead when isManga => "PLANNING",
    TrackStatus.planToWatch when !isManga => "PLANNING",
    _ => "REPEATING",
  };
}

/// [score], out of 100, as an account of score format [format] shows it.
String anilistScoreText(int score, String format) {
  return switch (format) {
    'POINT_5' => switch (score) {
      0 => "0 ★",
      _ => "${(score + 10) ~/ 20} ★",
    },
    'POINT_3' => switch (score) {
      0 => "-",
      <= 35 => "😦",
      <= 60 => "😐",
      _ => "😊",
    },
    _ => _scoreNumber(score, format),
  };
}

String _scoreNumber(int score, String format) {
  return switch (format) {
    "POINT_10" => (score / 10).toString(),
    "POINT_100" => score.toString(),
    "POINT_5" => switch (score) {
      0 => "0",
      < 30 => "1",
      < 50 => "2",
      < 70 => "3",
      < 90 => "4",
      _ => "5",
    },
    "POINT_3" => switch (score) {
      0 => "0",
      <= 35 => ":(",
      <= 60 => ":|",
      _ => ":)",
    },
    "POINT_10_DECIMAL" => (score / 10).toString(),
    _ => throw ("Unknown score type"),
  };
}

/// The top of the score picker and its step for score format [format].
(int, int) anilistScoreRange(String format) {
  return switch (format) {
    'POINT_10' => (100, 10),
    'POINT_100' => (100, 1),
    'POINT_5' => (100, 20),
    'POINT_3' => (100, 30),
    _ => (100, 1),
  };
}

/// AniList's 0-100 average on the 0-10 scale the other trackers use.
double? anilistAverageOutOfTen(Object? average) =>
    average is num ? average / 10 : null;
