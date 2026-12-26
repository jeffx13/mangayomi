import 'package:flutter/foundation.dart';

/// A place another device moved on, as a sync just brought it.
class PulledPlace {
  const PulledPlace({
    required this.mangaId,
    required this.chapterId,
    required this.current,
    this.device,
    this.lastPageRead,
    this.position,
    this.isRead = false,
  });

  final int mangaId;
  final int chapterId;

  /// The title's History now points here, from another chapter.
  final bool current;

  /// What the other device calls itself, where it said.
  final String? device;
  final String? lastPageRead;
  final String? position;
  final bool isRead;
}

/// What the last page of a pull brought; an open reader or player listens.
final pulledPlaces = ValueNotifier<List<PulledPlace>>(const []);

/// The one of [places] an open [chapterId] of [mangaId] has to offer: where the
/// title has moved to, else the chapter's own new place.
PulledPlace? placeFor(
  List<PulledPlace> places, {
  required int? mangaId,
  required int? chapterId,
}) {
  PulledPlace? own;
  for (final place in places) {
    if (place.mangaId != mangaId) continue;
    if (place.current && place.chapterId != chapterId) return place;
    if (place.chapterId == chapterId) own = place;
  }
  return own;
}

/// The places of one page, gathered as it is applied.
class PulledPlaces {
  final _found = <int, PulledPlace>{};

  void moved(PulledPlace place) {
    final before = _found[place.chapterId];
    _found[place.chapterId] = before == null || place.current ? place : before;
  }

  void publish() {
    if (_found.isNotEmpty) pulledPlaces.value = [..._found.values];
  }
}
