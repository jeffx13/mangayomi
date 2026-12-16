import 'package:collection/collection.dart';

/// A contents item: where it starts, as a fraction of the book, its depth,
/// name and link.
typedef BookTick = ({double f, int depth, String label, String href});

/// The contents items in [m], a message from the page, in the order of their
/// places.
List<BookTick> ticksIn(Map<String, dynamic> m) {
  final ticks = [
    for (final t in (m['ticks'] as List? ?? const []).cast<Map>())
      (
        f: (t['f'] as num).toDouble(),
        depth: (t['depth'] as num?)?.toInt() ?? 0,
        label: '${t['label'] ?? ''}',
        href: '${t['href'] ?? ''}',
      ),
  ];
  // Stable: at the same place, a chapter stays after its part.
  mergeSort(ticks, compare: (a, b) => a.f.compareTo(b.f));
  return ticks;
}

/// Where Next chapter ([step] 1) and Previous chapter (-1) go from the page's
/// place [at], its relocate message, as a target for the page's goTo. Back
/// from inside a chapter is to its start, and from the first one to the start
/// of the book; null where there is nowhere to go. [ticks] is in order.
Object? chapterBeside(
  List<BookTick> ticks,
  Map<String, dynamic>? at,
  int step,
) {
  if (at == null || ticks.isEmpty) return null;
  const noise = 1e-9;
  final start = (at['start'] as num?)?.toDouble() ?? 0;
  final end = (at['fraction'] as num?)?.toDouble() ?? start;
  final href = (at['toc'] as Map?)?['href'];
  // By its link first: the place of one in the middle of a file is an estimate.
  final here =
      ticks.firstWhereOrNull((t) => t.href == href) ??
      ticks.lastWhereOrNull((t) => t.f <= start + noise);
  final f = here?.f ?? -1;
  if (step > 0) return ticks.firstWhereOrNull((t) => t.f > f + noise)?.href;
  // Less than half a page past its start counts as there.
  if (here != null && start - f > (end - start) / 2 + noise) return here.href;
  return ticks.lastWhereOrNull((t) => t.f < f - noise)?.href ??
      ((here?.f ?? start) > noise ? 0 : null);
}

/// Where the reader opens a chapter, as the page's `position` argument: the
/// page's own position (after a reload, unless that shows a chapter that did
/// not load), a place set for this chapter
/// ([pendingCfi]), the chapter's [saved] position (the page's, or the voice's
/// when read aloud went on without it), its old section fraction, or the
/// start of the text. [index] is the chapter's row, [section] its id in
/// the book, [lastPageRead] its stored fraction, and [fresh] whether no
/// chapter of the book has been touched. An empty map opens at the start of
/// the text.
Map<String, dynamic> openingPlace({
  required Map<String, dynamic>? at,
  required String? pendingCfi,
  required int index,
  required String section,
  required bool web,
  required Map<String, dynamic>? saved,
  required String? lastPageRead,
  required bool fresh,
}) {
  if (at != null && at['failed'] != true) {
    return {'cfi': at['stored'] ?? at['cfi'], 'index': at['index']};
  }
  if (pendingCfi != null) return {'cfi': pendingCfi, 'index': index};
  // A web novel's sections are its chapters, by row.
  final id = web ? '$index' : section;
  if (saved?['cfi'] case final String cfi when cfi.isNotEmpty) {
    return {'cfi': cfi, 'index': index};
  }
  // Where the voice was, or from an older index that gave this section a
  // chapter of its own.
  final spoken = saved?['after'] is String;
  if (saved?['section'] case final String s
      when s.isNotEmpty && !web || spoken) {
    return {
      'section': web ? id : s,
      'fraction': (saved?['at'] as num?) ?? 0,
      if (spoken) ...{
        'start': saved?['start'],
        'before': saved?['before'],
        'after': saved?['after'],
      },
    };
  }
  final f = double.tryParse(lastPageRead ?? '') ?? 0;
  if (id.isNotEmpty && f > 0 && f < 1) return {'section': id, 'fraction': f};
  if (web || id.isEmpty || (fresh && index <= 0)) {
    return web && index > 0 ? {'section': id} : {};
  }
  return {'section': id};
}
