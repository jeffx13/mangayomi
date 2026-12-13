import 'package:mangayomi/l10n/generated/app_localizations.dart';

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
