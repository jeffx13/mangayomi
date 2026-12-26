import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';

/// [seconds] as days, hours and minutes in the app's language, leaving out
/// the empty units, and `0` minutes for less than one.
String durationText(AppLocalizations l10n, int seconds) {
  if (seconds < 0) seconds = 0;
  final days = seconds ~/ 86400;
  final hours = seconds % 86400 ~/ 3600;
  final minutes = seconds % 3600 ~/ 60;
  return [
    if (days > 0) l10n.duration_days(days),
    if (hours > 0) l10n.duration_hours(hours),
    if (minutes > 0 || days + hours == 0) l10n.duration_minutes(minutes),
  ].join(' ');
}

/// [time] as a clock shows it: "0:27", "1:11:57".
String clockTime(Duration time) {
  String two(int n) => '$n'.padLeft(2, '0');
  final hours = time.inHours;
  final minutes = time.inMinutes % 60;
  final seconds = two(time.inSeconds % 60);
  return hours > 0 ? '$hours:${two(minutes)}:$seconds' : '$minutes:$seconds';
}

/// How long the files of [chapters] last together; null while the length of
/// one is not known: some formats tell it only once played.
Duration? totalLength(Iterable<Chapter> chapters) {
  var total = 0;
  for (final chapter in chapters) {
    final ms = int.tryParse(chapter.duration ?? '') ?? 0;
    if (ms <= 0) return null;
    total += ms;
  }
  return Duration(milliseconds: total);
}

/// [time] in hours and minutes, at least one.
String listeningTime(AppLocalizations l10n, Duration time) {
  final minutes = (time.inSeconds / 60).round();
  if (minutes < 60) return l10n.duration_minutes(minutes < 1 ? 1 : minutes);
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? l10n.duration_hours(hours)
      : l10n.book_hours_minutes(hours, rest);
}

/// [time] still to come, told by the second within the last hour.
String countdown(AppLocalizations l10n, Duration time) {
  final seconds = time.inSeconds;
  if (seconds >= 3600) {
    return listeningTime(l10n, Duration(minutes: (seconds / 60).ceil()));
  }
  return seconds < 60
      ? l10n.seconds_short(seconds)
      : l10n.minutes_seconds(seconds ~/ 60, seconds % 60);
}

/// "12 min left" of a file heard in part; null where it was not, or its length
/// is not known.
String? audioTimeLeft(AppLocalizations l10n, Chapter chapter) {
  final length = totalLength([chapter]);
  final at = Duration(
    milliseconds: int.tryParse(chapter.lastPageRead ?? '') ?? 0,
  );
  return length == null ||
          (chapter.isRead ?? false) ||
          at <= const Duration(seconds: 1) ||
          at >= length
      ? null
      : l10n.audio_time_left(listeningTime(l10n, length - at));
}
