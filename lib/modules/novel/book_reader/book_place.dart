/// Where the reader opens a chapter, as the page's `position` argument: the
/// page's own position (after a reload), a place set for this chapter
/// ([pendingCfi]), the chapter's [saved] position, its old section fraction,
/// or the start of the text. [index] is the chapter's row, [section] its id in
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
  if (at != null) {
    return {'cfi': at['stored'] ?? at['cfi'], 'index': at['index']};
  }
  if (pendingCfi != null) return {'cfi': pendingCfi, 'index': index};
  // A web novel's sections are its chapters, by row.
  final id = web ? '$index' : section;
  if (saved?['cfi'] case final String cfi when cfi.isNotEmpty) {
    return {'cfi': cfi, 'index': index};
  }
  // From an older index that gave this section a chapter of its own.
  if (saved?['section'] case final String s when s.isNotEmpty && !web) {
    return {'section': s, 'fraction': (saved?['at'] as num?) ?? 0};
  }
  final f = double.tryParse(lastPageRead ?? '') ?? 0;
  if (id.isNotEmpty && f > 0 && f < 1) return {'section': id, 'fraction': f};
  if (web || id.isEmpty || (fresh && index <= 0)) {
    return web && index > 0 ? {'section': id} : {};
  }
  return {'section': id};
}
