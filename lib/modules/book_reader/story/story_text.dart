/// What of a book up to the page is put before the AI, for who a name is and
/// for the story so far.
library;

import 'dart:math' as math;

import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';

/// A section's text up to the page, [length] long when whole.
typedef StorySection = ({int section, String text, int length});

/// Text of one chapter, counted from 1; null where the book names none.
typedef StoryPart = ({int? chapter, String text});

/// A summary told before, up to [offset] in [section].
typedef StorySummary = ({int section, int offset, String text});

/// Where the chapters start: the contents' lowest entries.
List<double> chapterStarts(List<BookTick> ticks) => [
  for (final (i, t) in ticks.indexed)
    if (i + 1 >= ticks.length || ticks[i + 1].depth <= t.depth) t.f,
];

/// [sections] cut where chapters begin; [starts] are the sections' places in
/// the book, as [chapters] are.
List<StoryPart> storyParts(
  List<StorySection> sections,
  List<double> starts,
  List<double> chapters,
) {
  final parts = <StoryPart>[];
  for (final s in sections) {
    final from = s.section < starts.length ? starts[s.section] : null;
    if (from == null || chapters.isEmpty || s.length == 0) {
      if (s.text.isNotEmpty) parts.add((chapter: null, text: s.text));
      continue;
    }
    final to = s.section + 1 < starts.length ? starts[s.section + 1] : 1.0;
    var chapter = chapters.lastIndexWhere((f) => f <= from + 1e-9) + 1;
    var at = 0;
    void cut(int end) {
      if (end <= at) return;
      parts.add((
        chapter: chapter == 0 ? null : chapter,
        text: s.text.substring(at, end),
      ));
      at = end;
    }

    for (var i = chapter; i < chapters.length && chapters[i] < to; i++) {
      final offset = ((chapters[i] - from) / (to - from) * s.length).round();
      if (offset >= s.text.length) break;
      cut(offset);
      chapter = i + 1;
    }
    cut(s.text.length);
  }
  return parts;
}

/// What of [sections] came after [before]; empty when nothing did.
List<StoryPart> partsSince(
  List<StorySection> sections,
  StorySummary before,
  List<double> starts,
  List<double> chapters,
) {
  // Cut into chapters while whole, as a chapter's place counts from the start.
  var told = before.offset;
  final own = <StoryPart>[];
  for (final part in storyParts(
    [...sections.where((s) => s.section == before.section)],
    starts,
    chapters,
  )) {
    if (part.text.length > told) {
      own.add((chapter: part.chapter, text: part.text.substring(told)));
    }
    told = math.max(0, told - part.text.length);
  }
  return [
    ...own,
    ...storyParts(
      [...sections.where((s) => s.section > before.section)],
      starts,
      chapters,
    ),
  ];
}

final _latin = RegExp(r'^[\x00-\u024f\u2018\u2019]+$');

/// The sentences that hold [name], with one before and after, in the book's
/// order.
List<StoryPart> passagesOf(List<StoryPart> parts, String name) {
  final find = _latin.hasMatch(name)
      ? RegExp(
          '(?<![\\p{L}\\p{N}])${RegExp.escape(name)}(?![\\p{L}\\p{N}])',
          unicode: true,
          caseSensitive: false,
        )
      : RegExp(RegExp.escape(name));
  final found = <StoryPart>[];
  for (final part in parts) {
    final text = part.text;
    final hits = find.allMatches(text).toList();
    if (hits.isEmpty) continue;
    final starts = sentenceStarts(text);
    var from = 0, to = 0;
    void keep() {
      if (to > from) {
        found.add((chapter: part.chapter, text: text.substring(from, to)));
      }
    }

    for (final hit in hits) {
      final at = sentenceAt(starts, hit.start);
      // Text without sentence ends is cut by length.
      final begin = math.max(starts[math.max(0, at - 1)], hit.start - 200);
      final end = math.min(
        at + 2 < starts.length ? starts[at + 2] : text.length,
        hit.end + 300,
      );
      if (begin > to) {
        keep();
        from = begin;
      }
      to = math.max(to, end);
    }
    keep();
  }
  return found;
}

/// Those of [passages] that fit in [room] tokens: the first ones, the latest
/// ones and some between, in the book's order.
List<StoryPart> pickPassages(List<StoryPart> passages, int room) {
  final n = passages.length;
  final order = <int>{0, 1, n - 1, n - 2, n - 3, n - 4, 2};
  // Then the middles of the gaps, halved again and again.
  for (var step = n ~/ 2; step > 0; step ~/= 2) {
    for (var i = step; i < n; i += step) {
      order.add(i);
    }
  }
  final picked = <int>[];
  var left = room;
  for (final i in order) {
    if (i < 0 || i >= n) continue;
    final cost = tokensFor(passages[i].text);
    if (cost > left) continue;
    left -= cost;
    picked.add(i);
  }
  return [for (final i in picked..sort()) passages[i]];
}

/// [parts] whole when they fit in [room] tokens; else the latest of them whole
/// in half of it, and the beginnings of the earlier chapters in the rest.
List<StoryPart> soFar(List<StoryPart> parts, int room) {
  final total = parts.fold(0, (sum, p) => sum + tokensFor(p.text));
  if (total <= room) return parts;
  final tail = <StoryPart>[];
  var left = room ~/ 2;
  var rest = parts.length;
  while (rest > 0 && left > 0) {
    final part = parts[rest - 1];
    final cost = tokensFor(part.text);
    if (cost <= left) {
      tail.insert(0, part);
      left -= cost;
      rest--;
      continue;
    }
    final keep = (part.text.length * left / cost).floor();
    tail.insert(0, (
      chapter: part.chapter,
      text: part.text.substring(part.text.length - keep),
    ));
    break;
  }
  final earlier = parts.sublist(0, rest);
  if (earlier.isEmpty) return tail;
  // About 80 tokens of a chapter still say what it is about.
  final count = math.min(earlier.length, math.max(1, room ~/ 2 ~/ 80));
  final share = room ~/ 2 ~/ count;
  return [
    for (var k = 0; k < count; k++)
      () {
        final part = earlier[k * earlier.length ~/ count];
        final cost = tokensFor(part.text);
        return (
          chapter: part.chapter,
          text: cost <= share
              ? part.text
              : '${part.text.substring(0, part.text.length * share ~/ cost)}…',
        );
      }(),
    ...tail,
  ];
}

String _written(List<StoryPart> parts) => [
  for (final p in parts)
    p.chapter == null ? p.text : '[Chapter ${p.chapter}] ${p.text}',
].join('\n\n');

/// A question about the book's own text, of which the model is to use nothing
/// else.
class StorySubject extends AskSubject {
  const StorySubject({
    super.selection = '',
    super.title,
    super.author,
    required this.heading,
    required this.parts,
    this.before = '',
  });

  /// What [parts] are.
  final String heading;
  final List<StoryPart> parts;

  /// The story up to where [parts] begin, as summarized before.
  final String before;

  @override
  String get context => [
    if (title.isNotEmpty)
      'The book: $title${author.isEmpty ? '' : ' by $author'}',
    if (before.isNotEmpty) 'The story until then, summarized:\n$before',
    '$heading\n\n${_written(parts)}',
  ].join('\n\n');

  @override
  String instructions(String language, bool long) =>
      'You help someone reading a book. Answer in $language, '
      '${long ? 'plainly, in up to three short paragraphs' : 'briefly and plainly'}. '
      'You may use **bold** and lists, no headings. Use nothing but the text '
      'given: nothing you know of the book from elsewhere, and nothing about '
      'what happens later. Where the text does not say, say so.';
}

String whoQuestion(String name) =>
    'Who or what is "$name"? Say who it is first, then in a new paragraph what '
    'happened the last time it appears, naming the chapter.';

const storyQuestion =
    'Tell the story so far: what one has to know to read on, then in a new '
    'paragraph what happened last.';

const longerQuestion = 'Tell it again at more length, from the same text only.';
