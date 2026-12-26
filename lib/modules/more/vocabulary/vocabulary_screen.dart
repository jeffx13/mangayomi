import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/utils/toast.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart' show bookLanguage;
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_media.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_settings.dart';
import 'package:mangayomi/modules/more/vocabulary/review.dart';
import 'package:mangayomi/modules/more/vocabulary/saved_word_sheet.dart';
import 'package:mangayomi/modules/more/vocabulary/saved_word_actions.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/models/manga.dart';

final vocabularyProvider = StreamProvider<List<VocabularyWord>>(
  (ref) => vocabularyRepository.watchAll(),
);

/// Hidden at once and deleted with the Undo message, so that sync only ever
/// sees a word go.
/// Words deleted that Undo can still bring back, hidden meanwhile.
final leavingWords = NotifierProvider<LeavingWords, Set<int>>(LeavingWords.new);

class LeavingWords extends Notifier<Set<int>> {
  @override
  Set<int> build() => const {};

  void delete(List<VocabularyWord> words, AppLocalizations l10n) {
    final ids = {for (final w in words) w.id!};
    state = {...state, ...ids};
    toastWithUndo(
      l10n.vocabulary_deleted(words.length),
      act: () => unawaited(vocabularyRepository.delete(words)),
      undo: () => state = state.difference(ids),
    );
  }
}

/// "tomorrow", "on Friday".
String whenNext(BuildContext context, DateTime next, DateTime now) {
  final l10n = context.l10n;
  final locale = currentLocale(context).toLanguageTag();
  return switch (calendarDays(now, next)) {
    <= 0 => l10n.vocabulary_when_later,
    1 => l10n.vocabulary_when_tomorrow,
    < 7 => l10n.vocabulary_when_day(DateFormat.EEEE(locale).format(next)),
    _ => l10n.vocabulary_when_day(DateFormat.MMMd(locale).format(next)),
  };
}

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  String _query = '';
  final _search = TextEditingController();
  final _field = FocusNode();

  @override
  void dispose() {
    _search.dispose();
    _field.dispose();
    super.dispose();
  }

  String? _book;
  String? _lang;
  final _selected = <int>{};
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final leaving = ref.watch(leavingWords);
    final words = [
      for (final w
          in ref.watch(vocabularyProvider).value ?? const <VocabularyWord>[])
        if (!leaving.contains(w.id)) w,
    ];
    final books = {
      for (final w in words)
        if (w.bookTitle.isNotEmpty) w.bookTitle,
    }.toList()..sort();
    final langs = {
      for (final w in words)
        if (bookLanguage(w.lang) case final l when l.isNotEmpty) l,
    }.toList()..sort();
    // A filter whose words were all deleted has no chip left to clear it.
    if (books.length < 2 || !books.contains(_book)) _book = null;
    if (langs.length < 2 || !langs.contains(_lang)) _lang = null;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final w in words)
        if ((_book == null || w.bookTitle == _book) &&
            (_lang == null || bookLanguage(w.lang) == _lang) &&
            vocabularyWordMatches(w, query))
          w,
    ];
    final selected = [
      for (final w in shown)
        if (_selected.contains(w.id)) w,
    ];
    final selecting = selected.isNotEmpty;
    // They scroll: over the search they'd leave a phone on its side no room for
    // the keyboard.
    final lines = [
      for (final line in [
        _reviewLine(context, words),
        // AnkiDroid takes neither AnkiMobile's links nor AnkiConnect.
        if (isIOS || isDesktop) _ankiLine(context, words),
      ])
        OffWhileSelecting(selecting: selecting, child: line),
    ];
    final page = Scaffold(
      appBar: selecting
          ? SelectionAppBar(
              count: selected.length,
              onClose: () => setState(_selected.clear),
              onAll: () => _select(shown),
              onBetween: () => _select(
                shown.sublist(
                  shown.indexOf(selected.first),
                  shown.indexOf(selected.last),
                ),
              ),
              onInvert: () => setState(() {
                for (final w in shown) {
                  _selected.remove(w.id) || _selected.add(w.id!);
                }
              }),
            )
          : AppBar(
              title: Text(l10n.vocabulary),
              actions: [
                IconButton(
                  tooltip: l10n.book_dictionary,
                  icon: const Icon(Symbols.menu_book_rounded),
                  onPressed: () => context.push('/dictionary'),
                ),
                if (shown.isNotEmpty)
                  IconButton(
                    tooltip: l10n.anki_export,
                    icon: const Icon(Symbols.ios_share_rounded),
                    onPressed: () => exportForAnki(ref, shown),
                  ),
                IconButton(
                  tooltip: l10n.anki_settings,
                  icon: const Icon(Symbols.tune_rounded),
                  onPressed: () => showShioriSheet<void>(
                    context,
                    title: l10n.anki_settings,
                    builder: (_) => const AnkiSettings(),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: BottomSelectBar(
        isVisible: selecting,
        actions: [
          ShioriBarAction(
            id: 'export',
            icon: const Icon(Symbols.ios_share_rounded),
            label: l10n.anki_export,
            onPressed: () => exportForAnki(ref, selected),
          ),
          ShioriBarAction(
            id: 'delete',
            icon: const Icon(Symbols.delete_rounded),
            label: l10n.delete,
            onPressed: () => _delete(selected),
          ),
        ],
      ),
      body: words.isEmpty
          ? ShioriEmptyState(
              mood: ShioriMood.smiling,
              title: l10n.vocabulary_empty,
              actionLabel: l10n.library,
              onAction: () => context.go(libraryRouteFor(ItemType.novel)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: ShioriSearchField(
                    controller: _search,
                    focusNode: _field,
                    hint: l10n.search,
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                if (books.length > 1 || langs.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        if (books.length > 1)
                          _filter(_book ?? l10n.vocabulary_all_books, {
                            '': l10n.vocabulary_all_books,
                            for (final b in books) b: b,
                          }, (v) => setState(() => _book = v)),
                        if (langs.length > 1)
                          _filter(
                            _lang == null
                                ? l10n.book_lookup_all
                                : languageName(_lang!),
                            {
                              '': l10n.book_lookup_all,
                              for (final l in langs) l: languageName(l),
                            },
                            (v) => setState(() => _lang = v),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? ShioriEmptyState(
                          mood: ShioriMood.searching,
                          title: l10n.vocabulary_no_match,
                          actionLabel: _book == null && _lang == null
                              ? l10n.clear
                              : l10n.clear_filters,
                          onAction: () => setState(() {
                            _search.clear();
                            _query = '';
                            _book = null;
                            _lang = null;
                          }),
                        )
                      : ListView.builder(
                          itemCount: lines.length + shown.length,
                          itemBuilder: (context, i) => i < lines.length
                              ? lines[i]
                              : _tile(shown[i - lines.length], selecting),
                        ),
                ),
              ],
            ),
    );
    return PageKeys(
      find: _field.requestFocus,
      close: () {
        if (selecting) {
          setState(_selected.clear);
          return true;
        }
        if (_query.isEmpty) return false;
        setState(() {
          _search.clear();
          _query = '';
        });
        return true;
      },
      child: page,
    );
  }

  Widget _reviewLine(BuildContext context, List<VocabularyWord> words) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final queue = reviewQueue(words, now);
    return ShioriSettingRow(
      icon: Symbols.school_rounded,
      title: l10n.vocabulary_review,
      subtitle: queue.waiting.isNotEmpty
          ? l10n.vocabulary_review_today(queue.waiting.length)
          : switch (queue.next) {
              null => l10n.vocabulary_review_nothing,
              final next => l10n.vocabulary_review_waits(
                whenNext(context, next, now),
              ),
            },
      arrow: true,
      onTap: () async {
        await context.push('/vocabularyReview');
        // A word answered Again may be up again by now.
        if (mounted) setState(() {});
      },
    );
  }

  /// Those Anki has no card of, or an older one where it can be updated.
  Widget _ankiLine(BuildContext context, List<VocabularyWord> words) {
    final unsent = ankiUnsent(words, update: !isIOS);
    if (unsent.isEmpty) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: ankiPreparing,
      builder: (context, preparing, _) => ShioriSettingRow(
        icon: Symbols.style_rounded,
        title: context.l10n.anki_send(unsent.length),
        enabled: !_sending && !preparing,
        onTap: () => _send(unsent),
      ),
    );
  }

  Future<void> _send(List<VocabularyWord> words) async {
    final l10n = context.l10n;
    final o = ref.read(bookReaderOptionsProvider);
    final target = ankiTargets(o);
    Future<AnkiMedia> media(VocabularyWord w) => ankiMedia(w, o);
    if (isIOS) return sendToAnkiMobile(words, target, l10n, media: media);
    setState(() => _sending = true);
    try {
      final done = await sendToAnkiConnect(words, target, l10n, media: media);
      if (done.sent > 0) botToast(l10n.anki_sent(done.sent), second: 3);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _select(Iterable<VocabularyWord> words) =>
      setState(() => _selected.addAll(words.map((w) => w.id!)));

  void _delete(List<VocabularyWord> words) {
    _selected.clear();
    ref.read(leavingWords.notifier).delete(words, context.l10n);
  }

  /// '' is all of them: a menu takes a null choice for none made.
  Widget _filter(
    String label,
    Map<String, String> options,
    void Function(String?) onSelected,
  ) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: ShioriMenuAnchor(
      menuChildren: [
        for (final MapEntry(:key, :value) in options.entries)
          ShioriMenuEntry(
            ShioriMenuItem(
              label: value,
              checked: value == label,
              onSelected: () => onSelected(key.isEmpty ? null : key),
            ),
          ),
      ],
      builder: (context, controller, _) => ActionChip(
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            const Icon(Symbols.arrow_drop_down_rounded, size: 18),
          ],
        ),
      ),
    ),
  );

  Widget _tile(VocabularyWord w, bool selecting) {
    final picked = _selected.contains(w.id);
    void toggle() =>
        setState(() => picked ? _selected.remove(w.id) : _selected.add(w.id!));
    final tile = ListTile(
      selected: picked,
      selectedTileColor: context.shiori.color.chosen,
      selectedColor: context.shiori.color.fg,
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: w.word),
            if (w.reading case final r? when r.isNotEmpty)
              TextSpan(
                text: '  $r',
                style: context.shiori.text.meta.copyWith(
                  color: context.shiori.color.fgMuted,
                ),
              ),
          ],
        ),
      ),
      subtitle: Text(
        [
          w.meaning.split('\n').first,
          if (_book == null && w.bookTitle.isNotEmpty) w.bookTitle,
        ].where((x) => x.isNotEmpty).join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: selecting
          ? toggle
          : () => showSavedWord(context, ref, w, onDelete: () => _delete([w])),
      onLongPress: toggle,
    );
    return GestureDetector(onSecondaryTap: toggle, child: tile);
  }
}
