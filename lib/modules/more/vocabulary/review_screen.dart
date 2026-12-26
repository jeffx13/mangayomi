import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/lookup_card_parts.dart'
    show SavedSentence;
import 'package:mangayomi/modules/more/vocabulary/review.dart';
import 'package:mangayomi/modules/more/vocabulary/saved_word_sheet.dart'
    show editSavedWord;
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart'
    show leavingWords, whenNext;
import 'package:mangayomi/modules/more/vocabulary/saved_word_actions.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

class VocabularyReviewScreen extends ConsumerStatefulWidget {
  const VocabularyReviewScreen({super.key});

  @override
  ConsumerState<VocabularyReviewScreen> createState() =>
      _VocabularyReviewScreenState();
}

class _VocabularyReviewScreenState
    extends ConsumerState<VocabularyReviewScreen> {
  /// The ids of the words still to answer; one answered Again goes to the end.
  final _stack = <int>[];

  bool _shown = false;
  bool _saving = false;
  int _limit = newWordsADay;

  /// For Undo, with the schedule it replaced.
  ({int id, Map<String, dynamic> before})? _last;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    // Read aloud waits while a word is heard.
    NovelTtsService.instance.goOn();
    super.dispose();
  }

  ReviewQueue _queue() =>
      reviewQueue(vocabularyRepository.getAll(), DateTime.now(), limit: _limit);

  void _fill() => _stack.addAll([for (final w in _queue().waiting) w.id!]);

  /// Without those sync took away, and those deleted here while Undo can bring
  /// them back.
  List<int> _left() {
    _stack.removeWhere((id) => vocabularyRepository.byId(id) == null);
    final leaving = ref.read(leavingWords);
    return [
      for (final id in _stack)
        if (!leaving.contains(id)) id,
    ];
  }

  VocabularyWord? _first() {
    final id = _left().firstOrNull;
    return id == null ? null : vocabularyRepository.byId(id);
  }

  void _show() {
    if (!_shown && _first() != null) setState(() => _shown = true);
  }

  Future<void> _answer(Grade grade) async {
    final word = _first();
    if (!_shown || _saving || word == null) return;
    _saving = true;
    final before = word.progress;
    answer(word, grade, DateTime.now());
    try {
      await vocabularyRepository.save(word);
    } finally {
      _saving = false;
    }
    if (!mounted) return;
    setState(() {
      _stack.remove(word.id);
      if (grade == Grade.again) _stack.add(word.id!);
      _last = (id: word.id!, before: before);
      _shown = false;
    });
  }

  Future<void> _undo() async {
    final last = _last;
    if (last == null || _saving) return;
    final word = vocabularyRepository.byId(last.id);
    if (word != null) {
      _saving = true;
      // Dated now, so it replaces the answer on other devices too.
      word.setSchedule({
        ...last.before,
        'scheduledAt': DateTime.now().millisecondsSinceEpoch,
      });
      try {
        await vocabularyRepository.save(word);
      } finally {
        _saving = false;
      }
    }
    if (!mounted) return;
    setState(() {
      _stack
        ..remove(last.id)
        ..insert(0, last.id);
      _last = null;
      _shown = false;
    });
  }

  void _tenMore() => setState(() {
    _limit = _queue().started + newWordsADay;
    _fill();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.watch(leavingWords);
    final word = _first();
    return CallbackShortcuts(
      bindings: {
        if (!_shown)
          const SingleActivator(LogicalKeyboardKey.space): _show
        else
          for (final (i, keys) in const [
            [LogicalKeyboardKey.digit1, LogicalKeyboardKey.numpad1],
            [LogicalKeyboardKey.digit2, LogicalKeyboardKey.numpad2],
            [LogicalKeyboardKey.digit3, LogicalKeyboardKey.numpad3],
            [LogicalKeyboardKey.digit4, LogicalKeyboardKey.numpad4],
          ].indexed)
            for (final key in keys)
              SingleActivator(key, includeRepeats: false): () =>
                  _answer(Grade.values[i]),
      },
      // Keeps the keys coming here once a focused button is gone.
      child: FocusScope(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            leading: const CloseButton(),
            centerTitle: true,
            title: word == null
                ? null
                : Text(l10n.vocabulary_review_left(_left().length)),
            actions: [
              IconButton(
                tooltip: l10n.undo,
                icon: const Icon(Symbols.undo_rounded),
                onPressed: _last == null ? null : _undo,
              ),
              if (word != null && _shown) _menu(context, word),
            ],
          ),
          body: word == null ? _done(context) : _card(context, word),
        ),
      ),
    );
  }

  /// What else can be done with the word answered.
  Widget _menu(BuildContext context, VocabularyWord word) {
    final l10n = context.l10n;
    return ShioriMenuButton(
      tooltip: l10n.more,
      items: [
        if (word.link != null)
          ShioriMenuItem(
            icon: Symbols.menu_book_rounded,
            label: l10n.vocabulary_go_to_place,
            onSelected: () => goToPlace(context, word),
          ),
        ShioriMenuItem(
          icon: Symbols.edit_note_rounded,
          label: l10n.book_note_hint,
          onSelected: () async {
            final edited = await editSavedWord(context, word, note: true);
            if (edited != null && mounted) setState(() {});
          },
        ),
        ShioriMenuItem(
          icon: Symbols.delete_rounded,
          label: l10n.delete,
          destructive: true,
          onSelected: () {
            ref.read(leavingWords.notifier).delete([word], l10n);
            setState(() => _shown = false);
          },
        ),
      ],
    );
  }

  Widget _done(BuildContext context) {
    final l10n = context.l10n;
    final queue = _queue();
    final message = [
      if (queue.reviewed > 0) l10n.vocabulary_review_count(queue.reviewed),
      if (queue.next case final next?)
        l10n.vocabulary_review_next(whenNext(context, next, DateTime.now())),
    ].join('\n');
    return ShioriEmptyState(
      mood: ShioriMood.asleep,
      title: queue.reviewed > 0
          ? l10n.vocabulary_review_done
          : l10n.vocabulary_review_nothing,
      message: message.isEmpty ? null : message,
      actionLabel: queue.more ? l10n.vocabulary_review_more : null,
      onAction: _tenMore,
    );
  }

  Widget _card(BuildContext context, VocabularyWord word) {
    final l10n = context.l10n;
    Widget narrow(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: child,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _shown ? null : _show,
            child: SingleChildScrollView(
              // A new word, or its answer, starts at the top.
              key: ValueKey((word.id, _shown)),
              padding: const EdgeInsets.all(ShioriSpace.s24),
              child: narrow(_face(context, word)),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.all(ShioriSpace.s16),
          child: narrow(
            _shown
                ? _answers(context, word)
                : ShioriButton(
                    key: ValueKey(word.id),
                    label: l10n.vocabulary_review_show,
                    expand: true,
                    autofocus: true,
                    maxLines: 2,
                    onPressed: _show,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _face(BuildContext context, VocabularyWord word) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final fg = tokens.color.fg;
    final muted = tokens.color.fgMuted;
    final body = tokens.text.body.copyWith(color: fg);
    // The book's own kind of face, where the system has one.
    final sentence = (_shown ? tokens.text.body : tokens.text.section).copyWith(
      color: _shown ? muted : fg,
      fontFamily: 'Georgia',
      fontFamilyFallback: const ['serif'],
      fontWeight: FontWeight.w400,
      height: 1.6,
    );
    Widget own(String text, Widget child) => Padding(
      padding: const EdgeInsets.only(top: ShioriSpace.s16),
      child: InOwnDirection(text, child: child),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Flexible(
              child: WholeText(
                word.word,
                maxLines: 3,
                style: tokens.text.screenTitle.copyWith(color: fg),
              ),
            ),
            if (canSpeakSaved)
              IconButton(
                tooltip: l10n.book_lookup_speak,
                icon: const Icon(Symbols.volume_up_rounded),
                onPressed: () => speakSaved(
                  context,
                  ref,
                  word,
                  // Answered before its recording came.
                  wanted: () => _left().firstOrNull == word.id,
                ),
              ),
          ],
        ),
        if (_shown) ...[
          if (word.reading case final r? when r.isNotEmpty)
            Text(r, style: tokens.text.body.copyWith(color: muted)),
          if (word.meaning.isNotEmpty)
            own(word.meaning, Text(word.meaning, style: body)),
        ],
        if (word.sentence.isNotEmpty && word.sentence != word.word)
          Padding(
            padding: const EdgeInsets.only(top: ShioriSpace.s16),
            child: SavedSentence(word.sentence, word.word, style: sentence),
          ),
        if (_shown) ...[
          if (word.note case final note? when note.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: ShioriSpace.s16),
              padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s16),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 3,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.book_note,
                    style: tokens.text.row.copyWith(color: fg),
                  ),
                  InOwnDirection(note, child: Text(note, style: body)),
                ],
              ),
            ),
          if (word.bookTitle.isNotEmpty)
            own(
              word.bookTitle,
              Text(
                word.bookTitle,
                style: tokens.text.meta.copyWith(color: muted),
              ),
            ),
        ],
      ],
    );
  }

  Widget _answers(BuildContext context, VocabularyWord word) {
    final l10n = context.l10n;
    final next = answers(word, DateTime.now());
    // As tall as each other, however far a label is scaled down.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s8,
        children: [
          for (final grade in Grade.values)
            Expanded(
              child: _AnswerButton(
                key: ValueKey((word.id, grade)),
                label: switch (grade) {
                  Grade.again => l10n.review_again,
                  Grade.hard => l10n.review_hard,
                  Grade.good => l10n.review_good,
                  Grade.easy => l10n.review_easy,
                },
                back: switch (next[grade]!.days) {
                  0 => l10n.duration_minutes(againAfter.inMinutes),
                  final days => l10n.review_days(days),
                },
                usual: grade == Grade.good,
                onTap: () => _answer(grade),
              ),
            ),
        ],
      ),
    );
  }
}

/// With when the word would come [back] after it.
class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    super.key,
    required this.label,
    required this.back,
    required this.usual,
    required this.onTap,
  });

  final String label, back;
  final bool usual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final scheme = Theme.of(context).colorScheme;
    final color = usual ? scheme.onPrimary : tokens.color.fg;
    // Scaled down rather than cut where the four leave little room.
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: style.copyWith(color: color)),
    );
    return Material(
      color: usual ? scheme.primary : scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      clipBehavior: Clip.antiAlias,
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: InkWell(
            autofocus: usual,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: ShioriSpace.s12,
                horizontal: ShioriSpace.s4,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  line(label, tokens.text.section),
                  line(back, tokens.text.meta),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
