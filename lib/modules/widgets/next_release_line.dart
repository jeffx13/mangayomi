import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:shiori/shiori.dart';

/// One quiet line saying when the next episode or chapter comes, or is
/// expected; where neither is known [otherwise], or nothing.
class NextReleaseLine extends ConsumerWidget {
  const NextReleaseLine({
    super.key,
    required this.manga,
    this.icon = true,
    this.otherwise,
    this.onTap,
  });

  final Manga manga;
  final bool icon;
  final String? Function(ReleaseOutlook outlook)? otherwise;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outlook = ref.outlook(manga);
    final next = outlook.next;
    final text = next == null
        ? otherwise?.call(outlook)
        : nextReleaseText(context, ref, next, manga.itemType);
    if (text == null) return const SizedBox.shrink();
    final tokens = context.shiori;
    final words = Text(
      text,
      style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
    );
    final line = !icon
        ? words
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: ShioriSpace.s4,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Symbols.event_rounded,
                  size: tokens.scaled(14),
                  color: tokens.color.fgMuted,
                ),
              ),
              Flexible(child: words),
            ],
          );
    if (onTap == null) return line;
    return InkWell(
      borderRadius: BorderRadius.circular(ShioriShape.badge),
      onTap: onTap,
      // The room to tap is below the words, which stay with the line above.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: line,
        ),
      ),
    );
  }
}

/// In the person's time zone, the day by its name within a week.
String nextReleaseText(
  BuildContext context,
  WidgetRef ref,
  Release next,
  ItemType kind,
) {
  final l10n = context.l10n;
  final now = DateTime.now();
  final at = next.at;
  // In UTC, where no day is 23 hours long.
  final days = DateTime.utc(
    at.year,
    at.month,
    at.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  String day() => days < 7
      ? DateFormat.EEEE(currentLocale(context).toLanguageTag()).format(at)
      : dateFormat(
          '${at.millisecondsSinceEpoch}',
          ref: ref,
          context: context,
          useRelativeTimesTamps: false,
        );
  final guessed = next.by == ReleaseWord.guess;
  if (next.number case final episode?
      when kind == ItemType.anime && next.timed && !guessed) {
    final time = timeOfDay(context, at);
    return switch (days) {
      0 => l10n.episode_airs_today(episode, time),
      1 => l10n.episode_airs_tomorrow(episode, time),
      _ => l10n.episode_airs(episode, day(), time),
    };
  }
  if (!guessed) {
    return switch (days) {
      <= 0 => l10n.next_release_today,
      1 => l10n.next_release_tomorrow,
      _ => l10n.next_release(day()),
    };
  }
  if (kind == ItemType.anime) {
    return switch (days) {
      <= 0 => l10n.episode_expected_today,
      1 => l10n.episode_expected_tomorrow,
      _ => l10n.episode_expected(day()),
    };
  }
  return switch (days) {
    <= 0 => l10n.chapter_expected_today,
    1 => l10n.chapter_expected_tomorrow,
    _ => l10n.chapter_expected(day()),
  };
}
