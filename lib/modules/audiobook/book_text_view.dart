import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/audiobook/book_letters.dart';
import 'package:mangayomi/modules/audiobook/book_listen_state.dart';
import 'package:mangayomi/modules/audiobook/book_text_files.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/page_lookup.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/book_voice/line_up.dart';
import 'package:mangayomi/services/book_voice/listening.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The index of the sentence heard at [at]: the last one begun, and the first
/// before any has.
int sentenceAt(List<Sentence> sentences, Duration at) {
  // A position a moment short of a sentence's start is in it.
  final ms = at.inMilliseconds + 200;
  var low = 0, high = sentences.length - 1;
  while (low < high) {
    final middle = (low + high + 1) >> 1;
    sentences[middle].start <= ms ? low = middle : high = middle - 1;
  }
  return low;
}

final _han = RegExp(r'\p{Script=Han}', unicode: true);
final _kana = RegExp(
  r'[\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _unspaced = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _letter = RegExp(r"[\p{L}\p{M}\p{N}'’\-]", unicode: true);

/// The word of [text] with the letter at [at], and where it starts; null on a
/// mark or a space. Chinese and Japanese ask [segment], else take one letter.
Future<(String, int)?> wordOfText(
  String text,
  int at, {
  required Future<String?> Function(String text, int at) segment,
}) async {
  if (!_letter.hasMatch(text[at])) return null;
  if (_unspaced.hasMatch(text[at])) {
    final word = await segment(text, at);
    if (word != null && word.isNotEmpty) {
      for (
        var i = text.indexOf(word);
        i >= 0 && i <= at;
        i = text.indexOf(word, i + 1)
      ) {
        if (at < i + word.length) return (word, i);
      }
    }
    return (text[at], at);
  }
  bool part(int i) => _letter.hasMatch(text[i]) && !_unspaced.hasMatch(text[i]);
  var start = at, end = at + 1;
  while (start > 0 && part(start - 1)) {
    start--;
  }
  while (end < text.length && part(end)) {
    end++;
  }
  return (text.substring(start, end), start);
}

/// The cover and what is being heard, above the text.
class BookTextTitle extends StatelessWidget {
  const BookTextTitle({
    super.key,
    required this.cover,
    required this.title,
    required this.book,
    required this.where,
    required this.onCover,
    required this.onWords,
  });

  final ImageProvider cover;
  final String title, book;

  /// Which chapter of how many, where the file has chapters.
  final String? where;

  final VoidCallback? onCover, onWords;

  @override
  Widget build(BuildContext context) {
    final t = context.shiori;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
      child: _row(context, t),
    );
  }

  Widget _row(BuildContext context, ShioriTokens t) {
    final under = t.text.meta.copyWith(
      color: Colors.white.withValues(alpha: Alphas.secondary),
    );
    return Row(
      spacing: ShioriSpace.s12,
      children: [
        GestureDetector(
          onTap: onCover,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(ShioriShape.badge),
            child: Image(
              image: cover,
              width: 36,
              height: 48,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => const SizedBox(width: 36, height: 48),
            ),
          ),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onWords,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.text.row.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  // A long name is cut short, never the chapter count.
                  Wrap(
                    spacing: ShioriSpace.s4,
                    children: [
                      Text(
                        where == null ? book : '$book ·',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: under,
                      ),
                      if (where case final where?) Text(where, style: under),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The book's text where the cover was, running along with the voice.
class BookTextArea extends ConsumerStatefulWidget {
  const BookTextArea({
    super.key,
    required this.chapter,
    required this.soundPath,
    required this.positions,
    required this.place,
    required this.onSeek,
    required this.onHold,
    required this.onAdd,
    this.locked = false,
  });

  final Chapter chapter;

  /// Where the file of sound lies, if it is one of this device.
  final String? soundPath;

  final Stream<Duration> positions;
  final Duration Function() place;
  final ValueChanged<Duration> onSeek;

  /// Stops the voice while a word is looked up; what it returns lets it go on.
  final VoidCallback Function() onHold;

  /// Asks where the text comes from. The page's to do: its sheets look alike.
  final VoidCallback onAdd;

  final bool locked;

  @override
  ConsumerState<BookTextArea> createState() => _BookTextAreaState();
}

class _BookTextAreaState extends ConsumerState<BookTextArea> {
  final _list = ListController();
  final _scroll = ScrollController();

  /// Always there, and empty until a word is held.
  final _card = OverlayPortalController()..show();
  final _current = ValueNotifier(0);
  StreamSubscription<Duration>? _positions;
  BookText? _text;
  bool _loading = true;
  int _asked = 0;

  /// Off once scrolled by hand, until "Back to the voice".
  bool _following = true;
  BookLookup? _lookup;
  VoidCallback? _resume;

  @override
  void initState() {
    super.initState();
    BookVoice.instance.addListener(_load);
    _follow();
    unawaited(_load());
  }

  void _follow() {
    unawaited(_positions?.cancel());
    _positions = widget.positions.listen(_at);
  }

  @override
  void didUpdateWidget(BookTextArea old) {
    super.didUpdateWidget(old);
    if (old.positions != widget.positions) _follow();
    if (old.chapter.id != widget.chapter.id ||
        old.soundPath != widget.soundPath) {
      _close();
      _text = null;
      _loading = true;
      _following = true;
      unawaited(_load());
    } else if (widget.locked && !old.locked) {
      _close();
    }
  }

  @override
  void dispose() {
    BookVoice.instance.removeListener(_load);
    unawaited(_positions?.cancel());
    _current.dispose();
    _list.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final asked = ++_asked;
    final text = await bookTextOf(widget.chapter, widget.soundPath);
    if (!mounted || asked != _asked) return;
    final old = _text;
    // More of the same book, as listening goes on.
    final grown = old != null && text != null && old.source == text.source;
    final same = grown && old.sentences.length == text.sentences.length;
    setState(() {
      _text = text;
      _loading = false;
    });
    _takeUp();
    if (same || text == null) return;
    _current.value = sentenceAt(text.sentences, widget.place());
    if (!grown || _following) _show(jump: true);
  }

  /// The file listening was last taken up for, so that one run that finds
  /// nothing to do does not start the next.
  int? _takenUp;

  /// Listening that was not stopped by hand goes on as its text shows.
  void _takeUp() {
    if (_takenUp == widget.chapter.id) return;
    final title = widget.chapter.mangaId!;
    final voice = BookVoice.instance;
    final listening = BookListening.instance;
    if (listening.title == title ||
        listening.fault(title) != null ||
        !voice.hasBook(title) ||
        voice.stopped(title) ||
        voice.listened(title) >= 1 && _text != null) {
      return;
    }
    // Every part of this file is heard, and nothing of the book was in it.
    if (voice.listened(title) >= 1 && voice.spans(widget.chapter).isNotEmpty) {
      return;
    }
    _takenUp = widget.chapter.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) listenOn(widget.chapter, widget.place());
    });
  }

  void _at(Duration position) {
    BookListening.instance.at(
      widget.chapter.mangaId!,
      widget.chapter,
      position,
    );
    final text = _text;
    if (text == null) return;
    final now = sentenceAt(text.sentences, position);
    if (now == _current.value) return;
    _current.value = now;
    if (_following) _show();
  }

  /// Brings the sentence heard a third of the way down.
  void _show({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_list.isAttached) return;
      final motion = ShioriMotion.of(context, ShioriMotion.enter);
      if (jump || motion == Duration.zero) {
        _list.jumpToItem(
          index: _current.value,
          scrollController: _scroll,
          alignment: 0.3,
        );
      } else {
        _list.animateToItem(
          index: _current.value,
          scrollController: _scroll,
          alignment: 0.3,
          duration: (_) => motion,
          curve: (_) => ShioriMotion.enterCurve,
        );
      }
    });
  }

  void _close() {
    if (_lookup == null) return;
    _lookup = null;
    _resume?.call();
    _resume = null;
  }

  Future<void> _holdWord(Sentence s, int index, int at) async {
    final manga = widget.chapter.manga.value!;
    final found = await wordOfText(
      s.text,
      at,
      segment: (text, at) => lookupChannel<String>('wordAt', {
        'text': text,
        'at': at,
      }).then((word) => word, onError: (Object _) => null),
    );
    if (found == null || !mounted) return;
    final (word, start) = found;
    final sentences = _text!.sentences;
    final paragraph = [
      for (var i = index - 4; i <= index + 4; i++)
        if (i >= 0 &&
            i < sentences.length &&
            sentences[i].paragraph == s.paragraph)
          sentences[i].text,
    ].join(' ');
    // A second word before the card is closed keeps what the first stopped.
    _resume ??= widget.onHold();
    setState(() {
      _lookup = BookLookup(
        text: word,
        manga: manga,
        chapter: widget.chapter,
        place: placeOfTime(Duration(milliseconds: s.start)),
        lang: _kana.hasMatch(s.text) ? 'ja' : '',
        sentence: s.text,
        sentenceAt: start,
        paragraph: paragraph,
        lower: true,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = _text;
    if (_loading) return const Center(child: ShioriLoading());
    if (text == null) return _none(context);
    final title = widget.chapter.mangaId!;
    final unfinished =
        BookVoice.instance.hasBook(title) &&
        BookVoice.instance.listened(title) < 1;
    final l10n = context.l10n;
    final sentences = text.sentences;
    final sample = sentences.take(20).map((s) => s.text).join();
    final letters = bookLetters(
      ref,
      chinese: _han.hasMatch(sample) && !_kana.hasMatch(sample),
    );
    final words = OverlayPortal(
      controller: _card,
      overlayChildBuilder: (context) => PopScope(
        canPop: _lookup == null,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) setState(_close);
        },
        child: Stack(
          children: [
            if (_lookup case final lookup?)
              PageLookupCard(
                key: ValueKey((lookup.text, lookup.sentence)),
                lookup: lookup,
                onClose: () => setState(_close),
              ),
          ],
        ),
      ),
      child: IgnorePointer(
        ignoring: widget.locked,
        // Holds and drags here are the text's, not the player's beneath.
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: () {},
          child: Stack(
            children: [
              // The lines leave softly, none cut through at an edge.
              ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) {
                  final fade = rect.height > 48 ? ShioriSpace.s24 : 0.0;
                  final edge = rect.height > 0 ? fade / rect.height : 0.0;
                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: const [
                      Colors.transparent,
                      Colors.black,
                      Colors.black,
                      Colors.transparent,
                    ],
                    stops: [0, edge, 1 - edge, 1],
                  ).createShader(Offset.zero & rect.size);
                },
                child: NotificationListener<UserScrollNotification>(
                  onNotification: (scroll) {
                    if (_following &&
                        scroll.direction != ScrollDirection.idle) {
                      setState(() => _following = false);
                    }
                    return false;
                  },
                  child: SuperListView.builder(
                    listController: _list,
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s24,
                      vertical: ShioriSpace.s16,
                    ),
                    itemCount: sentences.length,
                    itemBuilder: (context, i) => _Line(
                      key: ValueKey(i),
                      sentence: sentences[i],
                      index: i,
                      current: _current,
                      letters: letters,
                      onTap: () {
                        widget.onSeek(
                          Duration(milliseconds: sentences[i].start),
                        );
                        setState(() => _following = true);
                        _current.value = i;
                        _show();
                      },
                      onWord: (at) => unawaited(_holdWord(sentences[i], i, at)),
                    ),
                  ),
                ),
              ),
              if (!_following && !widget.locked)
                Positioned(
                  left: ShioriSpace.s16,
                  right: ShioriSpace.s16,
                  bottom: ShioriSpace.s8,
                  child: Center(
                    child: ShioriButton(
                      variant: ShioriButtonVariant.secondary,
                      icon: Symbols.graphic_eq_rounded,
                      label: l10n.sound_text_back,
                      onPressed: () {
                        setState(() => _following = true);
                        _show();
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        if (unfinished)
          IgnorePointer(
            ignoring: widget.locked,
            child: ListenLine(file: widget.chapter, place: widget.place),
          ),
        Expanded(child: words),
      ],
    );
  }

  Widget _none(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: ListenableBuilder(
        listenable: listenChanges,
        builder: (context, _) {
          final l10n = context.l10n;
          final title = widget.chapter.mangaId!;
          final listening = BookListening.instance;
          final running = listening.title == title;
          final add = widget.onAdd;
          if (!BookVoice.instance.hasBook(title)) {
            return ShioriEmptyState(
              compact: true,
              mood: ShioriMood.smiling,
              title: l10n.sound_text_none,
              message: l10n.sound_text_none_hint,
              actionLabel: l10n.sound_text_add,
              onAction: widget.locked ? null : add,
            );
          }
          // All heard, and none of the book in this file.
          final missed =
              !running &&
              BookVoice.instance.listened(title) >= 1 &&
              BookVoice.instance.spans(widget.chapter).isNotEmpty;
          final ended = missed || !running && !mayListen(title);
          return ShioriEmptyState(
            compact: true,
            mood: missed ? ShioriMood.searching : ShioriMood.smiling,
            title: missed
                ? l10n.sound_listen_no_match
                : running
                ? l10n.sound_listening_this
                : l10n.sound_text_none,
            message: missed ? null : listenWords(l10n, title),
            actionLabel: ended
                ? l10n.sound_text_replace
                : running
                ? l10n.sound_listen_stop
                : l10n.sound_listen_go_on,
            onAction: widget.locked
                ? null
                : ended
                ? add
                : running
                ? listening.stop
                : () => listenOn(widget.chapter, widget.place()),
            secondaryLabel: ended || running ? null : l10n.sound_text_replace,
            onSecondary: widget.locked || ended || running ? null : add,
          );
        },
      ),
    ),
  );
}

/// One sentence: strong while heard, fainter the further from that one.
class _Line extends StatefulWidget {
  const _Line({
    super.key,
    required this.sentence,
    required this.index,
    required this.current,
    required this.letters,
    required this.onTap,
    required this.onWord,
  });

  final Sentence sentence;
  final int index;
  final ValueNotifier<int> current;
  final TextStyle letters;
  final VoidCallback onTap;

  /// The letter held, in the sentence.
  final ValueChanged<int> onWord;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  final _text = GlobalKey();

  void _hold(LongPressStartDetails held) {
    final box = _text.currentContext?.findRenderObject();
    if (box is! RenderParagraph) return;
    final finger = box.globalToLocal(held.globalPosition);
    final at = box.getPositionForOffset(finger).offset;
    // The place is between two letters: the one under the finger of the two.
    for (final i in [at, at - 1]) {
      if (i < 0 || i >= widget.sentence.text.length) continue;
      final boxes = box.getBoxesForSelection(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      );
      if (boxes.any((b) => b.toRect().inflate(4).contains(finger))) {
        unawaited(HapticFeedback.selectionClick());
        return widget.onWord(i);
      }
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.current,
    builder: (context, current, _) {
      final away = (widget.index - current).abs();
      final alpha = switch (away) {
        0 => 1.0,
        1 => 0.5,
        2 => 0.4,
        _ => 0.32,
      };
      final said = widget.sentence.text;
      final style = widget.letters.copyWith(
        color: Colors.white.withValues(alpha: alpha),
        fontWeight: away != 0
            ? widget.letters.fontWeight
            : widget.letters.fontWeight == FontWeight.w600
            ? FontWeight.w800
            : FontWeight.w600,
      );
      return Semantics(
        button: true,
        selected: away == 0,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPressStart: _hold,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
            child: Text(
              said,
              key: _text,
              textDirection: Bidi.detectRtlDirectionality(said)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              textAlign: TextAlign.start,
              style: style,
            ),
          ),
        ),
      );
    },
  );
}
