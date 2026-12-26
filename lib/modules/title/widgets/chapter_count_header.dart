import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/add_torrent_dialog.dart';
import 'package:mangayomi/modules/title/audio_length.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/chapter_sort_labels.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/modules/title/widgets/missing_chapters_label.dart';
import 'package:mangayomi/modules/title/widgets/split_chapters_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/chapter_gaps.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:shiori/shiori.dart';

class ChapterCountHeader extends ConsumerWidget {
  final Manga manga;
  final int chapterLength;
  final bool isLocalArchive;

  /// null where the filters hide the chapter.
  final Chapter? current;
  final VoidCallback? onJumpToCurrent;

  /// Opens the sheet to sort and display; null while there is nothing to sort.
  final VoidCallback? onSort;

  /// Asks for a number to go to, by a tap on how many there are.
  final VoidCallback? onNumber;

  const ChapterCountHeader({
    super.key,
    required this.manga,
    required this.chapterLength,
    required this.isLocalArchive,
    this.current,
    this.onJumpToCurrent,
    this.onSort,
    this.onNumber,
  });

  /// "Go to 13" where the chapter has a number.
  String _jumpLabel(AppLocalizations l10n, bool episodes) {
    final number = current == null
        ? null
        : ChapterRecognition().seasonAndNumberOf(manga.name ?? '', current!).$2;
    if (number == null || number >= ChapterRecognition.largestChapterNumber) {
      return episodes ? l10n.current_episode : l10n.current_chapter;
    }
    return l10n.go_to_number(
      number == number.truncate() ? '${number.truncate()}' : '$number',
    );
  }

  Future<void> _addChapters(BuildContext context, WidgetRef ref) async {
    if (manga.source == "torrent") {
      addTorrent(context, manga: manga);
      return;
    }
    try {
      final splitChapters = manga.itemType == ItemType.novel
          ? await showSplitChaptersDialog(context)
          : true;
      if (!context.mounted || splitChapters == null) return;
      await ref.read(
        importArchivesFromFileProvider(
          itemType: manga.itemType,
          manga,
          splitChapters: splitChapters,
        ).future,
      );
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'add chapters');
    }
  }

  String _order(WidgetRef ref, AppLocalizations l10n) {
    final sort = ref.watch(sortChapterStateProvider(mangaId: manga.id!));
    final picked = ChapterSortBy.values.elementAtOrNull(sort.index!);
    // As the sheet shows it: a way that no longer tells them apart is gone.
    final shown =
        picked != null &&
            chapterSortApplies(picked, manga.name ?? '', manga.chapters)
        ? picked
        : ChapterSortBy.order;
    return shown.direction(l10n, ascending: sort.reverse!);
  }

  static double _textWidth(BuildContext context, String text, TextStyle style) {
    var drawn = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      drawn = drawn.copyWith(fontWeight: FontWeight.bold);
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: drawn),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  /// Every chapter and the jump counted, so that filtering moves nothing.
  bool _wordsFit(
    BuildContext context, {
    required double width,
    required String count,
    required String? jump,
    required bool add,
    String? addWords,
    required String? order,
  }) {
    final tokens = context.shiori;
    final label = tokens.text.row.copyWith(fontWeight: FontWeight.w700);
    double button(String text, {bool icon = false}) => math.max(
      tokens.density.minTarget,
      _textWidth(context, text, label) +
          2 * ShioriSpace.s16 +
          (icon ? tokens.scaled(20) + ShioriSpace.s8 : 0),
    );
    var counted = _textWidth(context, count, tokens.text.section);
    final missing = manga.missingChapterRanges().numberCount;
    if (missing > 0) {
      final l10n = context.l10n;
      counted = math.max(
        counted,
        _textWidth(
              context,
              manga.itemType == ItemType.anime
                  ? l10n.missing_episodes(missing)
                  : l10n.missing_chapters(missing),
              tokens.text.meta,
            ) +
            ShioriSpace.s4 +
            tokens.scaled(14),
      );
    }
    final buttons = [
      if (jump != null) button(jump),
      if (addWords != null)
        button(addWords, icon: true)
      else if (add)
        tokens.density.minTarget,
      order == null ? tokens.density.minTarget : button(order, icon: true),
    ];
    // The row's start, the count's sides and the spaces between the buttons.
    return buttons.fold(
              counted + 3 * ShioriSpace.s8,
              (sum, wide) => sum + wide,
            ) +
            (buttons.length - 1) * ShioriSpace.s8 <=
        width;
  }

  Widget _sortButton(
    BuildContext context,
    String order, {
    required bool words,
  }) {
    final said = '${context.l10n.sort_and_display} · $order';
    const arrows = Symbols.swap_vert_rounded;
    if (!words) {
      return IconButton(
        tooltip: said,
        onPressed: onSort,
        icon: const Icon(arrows),
      );
    }
    return Tooltip(
      message: said,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: said,
        onTap: onSort,
        excludeSemantics: true,
        child: ShioriButton.quiet(
          label: order,
          icon: arrows,
          iconAtEnd: true,
          onPressed: onSort,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isAnime = manga.itemType == ItemType.anime;
    final isAudio = isAudioTitle(manga);
    final total = withoutTrailers(manga.chapters).length;
    // While filters hide some, how many of all are listed.
    String counted(int length) => isAudio
        ? audioTitleProgress(l10n, manga.chapters)
        : length < total
        ? l10n.shown_of_all(length, total)
        : countOfChapters(l10n, manga.itemType, length);
    final all = counted(total);
    final section = context.shiori.text.section.copyWith(
      color: context.shiori.color.fg,
    );
    final count = Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _tappable(
            context,
            isAudio ? null : onNumber,
            isAnime ? l10n.go_to_episode : l10n.go_to_chapter,
            Stack(
              children: [
                // Keeps the room of every chapter's count while some are
                // hidden.
                _room(Text(all, style: section)),
                Text(counted(chapterLength), style: section),
              ],
            ),
          ),
          MissingChaptersLabel(manga: manga),
        ],
      ),
    );
    // An audiobook's few files are all in sight: nowhere to jump to.
    final jump = current == null || isAudio && manga.chapters.length <= 5
        ? null
        : _jumpLabel(l10n, isAnime && !isAudio);
    final add = !isLocalArchive
        ? null
        : isAudio
        ? l10n.add_files
        : isAnime
        ? l10n.add_episodes
        : l10n.add_chapters;
    final order = onSort == null ? null : _order(ref, l10n);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: context.shiori.density.minTarget,
        minWidth: double.infinity,
      ),
      child: Padding(
        // The quiet button's own padding ends it at the page's margin.
        padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s8),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final words =
                order != null &&
                _wordsFit(
                  context,
                  width: constraints.maxWidth,
                  count: all,
                  jump: jump,
                  add: add != null,
                  addWords: isAudio ? add : null,
                  order: order,
                );
            // An audiobook's "Add files" has its words where the row has room
            // for them, if not for the order's too.
            final addSaid =
                isAudio &&
                add != null &&
                (words ||
                    _wordsFit(
                      context,
                      width: constraints.maxWidth,
                      count: all,
                      jump: jump,
                      add: true,
                      addWords: add,
                      order: null,
                    ));
            // The buttons go below the count where they don't fit beside it.
            return Wrap(
              alignment: WrapAlignment.spaceBetween,
              runAlignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                count,
                if (jump != null || add != null || order != null)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: ShioriSpace.s8,
                    children: [
                      if (jump != null)
                        onJumpToCurrent == null
                            ? _room(
                                ShioriButton.quiet(
                                  label: jump,
                                  onPressed: null,
                                ),
                              )
                            : ShioriButton.quiet(
                                label: jump,
                                onPressed: onJumpToCurrent,
                              ),
                      if (addSaid)
                        ShioriButton.quiet(
                          label: add,
                          icon: Symbols.add_rounded,
                          onPressed: () => _addChapters(context, ref),
                        )
                      else if (add != null)
                        // Words here would break the row in two.
                        IconButton(
                          tooltip: add,
                          onPressed: () => _addChapters(context, ref),
                          icon: const Icon(Symbols.add_rounded),
                        ),
                      if (order != null)
                        // They change what is listed under a selection.
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: words ? 0 : ShioriSpace.s4,
                          ),
                          child: Consumer(
                            builder: (context, ref, child) => OffWhileSelecting(
                              selecting: ref.watch(isLongPressedStateProvider),
                              child: child!,
                            ),
                            child: _sortButton(context, order, words: words),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The count as a button, a finger's height without moving what follows.
  Widget _tappable(
    BuildContext context,
    VoidCallback? onTap,
    String hint,
    Widget count,
  ) => onTap == null
      ? count
      : Semantics(
          button: true,
          onTapHint: hint,
          child: InkWell(
            borderRadius: BorderRadius.circular(ShioriShape.badge),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
              child: count,
            ),
          ),
        );

  /// The room [child] takes, without it.
  static Widget _room(Widget child) => Visibility(
    visible: false,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: child,
  );
}
