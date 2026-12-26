import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel_reader/utils/reading_time.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

/// Foliate's [minutes] assume 1600 characters a minute, not the reader's [pace].
int? readingMinutes(Object? minutes, double pace) {
  if (minutes is! num) return null;
  final m = (minutes * 1600 / (isReadingPace(pace) ? pace : 1600)).ceil();
  return m > 0 ? m : null;
}

String timeLeftInBook(AppLocalizations l10n, int minutes) =>
    l10n.book_time_left_book(
      minutes < 60
          ? l10n.book_sleep_in(minutes)
          : l10n.book_hours_minutes(minutes ~/ 60, minutes % 60),
    );

/// A tap on the progress moves on to the next kind.
class BookStatusLine extends ConsumerWidget {
  const BookStatusLine({
    super.key,
    required this.at,
    required this.options,
    required this.book,
    required this.chapters,
    required this.lastPage,
    required this.locked,
    required this.style,
  });

  final Map<String, dynamic> at;
  final BookReaderOptions options;
  final String book;

  final int? chapters;

  final String? lastPage;
  final bool locked;
  final TextStyle style;

  static const height = 44.0;

  /// Centers the text as a bar would, inside the taller touch area.
  static const double _lift = 8;

  /// The margin before the progress that takes its taps.
  static const double _tap = 24;

  List<(String, String)> _progress(
    BuildContext context,
    bool Function(String) fits,
  ) {
    final l10n = context.l10n;
    final time = at['time'] as Map?;
    final chapter = readingMinutes(time?['section'], options.pace);
    final book = readingMinutes(time?['total'], options.pace);
    final left = (at['pagesLeft'] as num?)?.toInt();
    final minutes = options.showTimeLeft && chapter != null
        ? l10n.book_minutes_left(chapter)
        : null;
    final pages = options.showPagesLeft && left != null && left > 0
        ? l10n.book_pages_left(left)
        : null;
    var both = minutes == null || pages == null
        ? null
        : '${l10n.book_sleep_in(chapter!)} · $pages';
    if (both != null && !fits(both)) both = null;
    return [
      if (both ?? minutes case final said?) ('chapter', said),
      if (options.showTimeLeft && book != null)
        ('book', timeLeftInBook(l10n, book)),
      if (pages != null && both == null) ('pages', pages),
      if (options.showPercent)
        ('percent', '${(((at['fraction'] as num?) ?? 0) * 100).floor()}%'),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final location = at['location'] as Map?;
    final print = at['printPage'] as String?;
    final index = (at['index'] as num?)?.toInt();
    final page = chapters != null
        ? index == null
              ? ''
              : l10n.book_chapter_of('${index + 1}', '$chapters')
        : print != null && lastPage != null
        ? l10n.book_page_of(print, lastPage!)
        : location == null
        ? ''
        : l10n.book_page_of(
            '${(location['current'] as num).toInt() + 1}',
            '${location['total']}',
          );
    final line = LayoutBuilder(
      builder: (context, box) {
        double width(String text) {
          final painter = TextPainter(
            text: TextSpan(
              text: text,
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout();
          final width = painter.width;
          painter.dispose();
          return width;
        }

        final free = box.maxWidth - (options.showPage ? width(page) : 0) - _tap;
        var joined = false;
        final shown = _progress(
          context,
          (text) => joined = width(text) <= free,
        );
        final i = shown.indexWhere((p) => p.$1 == options.statusShows);
        final current = shown.isEmpty ? null : shown[i < 0 ? 0 : i];
        // The right side ends at the edge, so both sides take their share.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (options.showPage)
              Flexible(
                flex: joined ? 0 : 2,
                fit: joined ? FlexFit.loose : FlexFit.tight,
                child: IgnorePointer(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: _lift),
                    child: Text(
                      page,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                ),
              ),
            if (current != null)
              Expanded(
                flex: 3,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  // Nothing to cycle, or locked: taps go on to the page.
                  child: IgnorePointer(
                    ignoring: shown.length < 2 || locked,
                    child: Semantics(
                      button: shown.length > 1,
                      hint: shown.length > 1 ? l10n.book_status_cycle : null,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          final next =
                              shown[(shown.indexOf(current) + 1) %
                                  shown.length];
                          ref
                              .read(bookReaderOptionsProvider.notifier)
                              .setFor(book, (o) => o.statusShows = next.$1);
                        },
                        // The rest of the line still turns the page.
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: _tap,
                          ),
                          child: SizedBox(
                            height: height,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              widthFactor: 1,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: _lift),
                                child: Text(
                                  current.$2,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: style,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    // The page's margin has room for little more.
    return MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: line);
  }
}
