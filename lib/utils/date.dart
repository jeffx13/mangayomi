import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// DateFormat construction parses the pattern each time; cache instances so
/// hot paths (grouped history/updates lists) don't rebuild them per call.
final _dateFormatCache = <String, DateFormat>{};

DateFormat _cachedFormatter(String pattern, String localeTag) =>
    _dateFormatCache.putIfAbsent(
      '$pattern|$localeTag',
      () => pattern == defaultDateFormat
          ? DateFormat.yMd(localeTag)
          : DateFormat(pattern, localeTag),
    );

/// The app's language, with the device's region where that speaks it: a date's
/// order differs between Britain and the United States.
String dateLocale(BuildContext context) {
  final app = currentLocale(context);
  final device = WidgetsBinding.instance.platformDispatcher.locale;
  return (app.countryCode ?? '').isEmpty &&
          device.languageCode == app.languageCode
      ? device.toLanguageTag()
      : app.toLanguageTag();
}

/// [date] with its weekday and month in full, and the year where that is not
/// plain: half a year away.
String longDate(BuildContext context, DateTime date) {
  final locale = dateLocale(context);
  return (date.difference(DateTime.now()).inDays.abs() < 180
          ? DateFormat.MMMMEEEEd(locale)
          : DateFormat.yMMMMEEEEd(locale))
      .format(date);
}

/// The time of [at], in 12 or 24 hours as the device says, never broken over
/// two lines.
String timeOfDay(BuildContext context, DateTime at) =>
    MaterialLocalizations.of(context)
        .formatTimeOfDay(
          TimeOfDay.fromDateTime(at),
          alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        )
        .replaceAll(' ', '\u00a0');

String dateFormat(
  String? timestamp, {
  required WidgetRef ref,
  required BuildContext context,
  String? stringDate,
  bool forHistoryValue = false,
  bool useRelativeTimesTamps = true,
  String dateFormat = "",
  bool showHOURorMINUTE = false,
  bool showInDaysFuture = false,
}) {
  final l10n = l10nLocalizations(context)!;
  final locale = dateLocale(context);
  final relativeTimestamps = ref.read(relativeTimesTampsStateProvider);
  final dateFrmt = ref.read(dateFormatStateProvider);
  final dateTime = stringDate != null
      ? DateTime.parse(stringDate)
      : DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp!));
  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = DateTime(now.year, now.month, now.day - 1);
  final aWeekAgo = DateTime(now.year, now.month, now.day - 7);

  if (date == today && useRelativeTimesTamps && relativeTimestamps != 0) {
    if (showHOURorMINUTE) {
      final difference = now.difference(dateTime);
      if (difference.inMinutes < 60) {
        return switch (difference.inMinutes) {
          0 => l10n.now,
          1 => l10n.n_minute_ago(difference.inMinutes),
          _ => l10n.n_minutes_ago(difference.inMinutes),
        };
      } else if (difference.inHours < 24) {
        return switch (difference.inHours) {
          1 => l10n.n_hour_ago(difference.inHours),
          _ => l10n.n_hours_ago(difference.inHours),
        };
      }
    }

    return l10n.today;
  } else if (date == yesterday &&
      useRelativeTimesTamps &&
      relativeTimestamps != 0) {
    return l10n.yesterday;
  } else if (useRelativeTimesTamps && relativeTimestamps == 2) {
    if (date.isAfter(aWeekAgo)) {
      final difference = today.difference(date).inDays.abs();
      return switch (difference) {
        1 =>
          showInDaysFuture
              ? l10n.in_n_day(difference)
              : l10n.n_day_ago(difference),
        != 7 =>
          showInDaysFuture
              ? l10n.in_n_days(difference)
              : l10n.n_days_ago(difference),
        _ => showInDaysFuture ? l10n.next_week : l10n.a_week_ago,
      };
    }
  }
  return forHistoryValue
      ? DateTime(dateTime.year, dateTime.month, dateTime.day).toString()
      : _cachedFormatter(
          dateFormat.isEmpty ? dateFrmt : dateFormat,
          locale,
        ).format(date);
}

String dateFormatHour(String timestamp, BuildContext context) => timeOfDay(
  context,
  DateTime.fromMillisecondsSinceEpoch(int.parse(timestamp)),
);

/// The day and the hour of [timestamp]: "Today 14:05".
String dateWithHour(
  String timestamp, {
  required WidgetRef ref,
  required BuildContext context,
}) =>
    '${dateFormat(timestamp, ref: ref, context: context)} '
    '${dateFormatHour(timestamp, context)}';

/// Stored for a format nobody chose: a date as the device's region writes it.
const defaultDateFormat = "M/d/y";

List<String> dateFormatsList = [
  defaultDateFormat,
  "MM/dd/yy",
  "dd/MM/yy",
  "yyyy-MM-dd",
  "dd MMM yyyy",
  "MMM dd, yyyy",
];

List<String> relativeTimestampsList(BuildContext context) {
  final l10n = l10nLocalizations(context)!;
  return [
    l10n.off,
    l10n.relative_timestamp_short,
    l10n.relative_timestamp_long,
  ];
}
