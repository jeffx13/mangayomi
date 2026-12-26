import 'dart:convert';

/// The trackers a source can name a title's id on, as extensions write them,
/// each with its sync id.
const trackersByName = {
  'mal': 1,
  'anilist': 2,
  'kitsu': 3,
  'simkl': 4,
  'bangumi': 7,
};

/// The ids in [value], which an extension gave as numbers or as text; what no
/// tracker here has is left out.
Map<String, int>? trackerIdsFrom(Object? value) {
  if (value is! Map) return null;
  final ids = <String, int>{};
  for (final name in trackersByName.keys) {
    final id = switch (value[name]) {
      final num id => id.toInt(),
      final String text => int.tryParse(text.trim()),
      _ => null,
    };
    if (id != null && id > 0) ids[name] = id;
  }
  return ids.isEmpty ? null : ids;
}

/// What [withSourceIds] kept, by sync id.
Map<int, int> decodeTrackerIds(String? kept) => {
  if (kept != null)
    for (final MapEntry(key: name, value: id)
        in (trackerIdsFrom(jsonDecode(kept)) ?? const {}).entries)
      trackersByName[name]!: id,
};

// The same JSON keeps {"off":{"anilist":ms},"seasonsAsked":[2]}: when a tracker
// was taken off (negative: linked again), the later wins (`joinTrackerIds`).

Map<String, dynamic> _kept(String? kept) =>
    kept == null ? {} : jsonDecode(kept) as Map<String, dynamic>;

String? _encode(Map<String, dynamic> kept) =>
    kept.isEmpty ? null : jsonEncode(kept);

/// [kept] with the ids [source] names now; none leave the old ones.
String? withSourceIds(String? kept, Map<String, int>? source) {
  if (source == null) return kept;
  return _encode(
    _kept(kept)
      ..removeWhere((name, _) => trackersByName.containsKey(name))
      ..addAll(source),
  );
}

Map<String, int> _off(Map<String, dynamic> kept) =>
    (kept['off'] as Map?)?.cast<String, int>() ?? const {};

/// The trackers, by sync id, the title was taken off by hand: it is not linked
/// there again by itself.
Set<int> trackersTakenOff(String? kept) => {
  for (final MapEntry(key: name, value: at) in _off(_kept(kept)).entries)
    if (at > 0) ?trackersByName[name],
};

/// [kept] with the tracker [syncId] taken off, or not, at [now]. A tracker no
/// source names an id on is never linked by itself, and is not kept.
String? withTrackerTakenOff(String? kept, int syncId, bool off, int now) {
  final name = trackersByName.keys
      .where((name) => trackersByName[name] == syncId)
      .firstOrNull;
  if (name == null || trackersTakenOff(kept).contains(syncId) == off) {
    return kept;
  }
  final all = _kept(kept);
  all['off'] = {..._off(all), name: off ? now : -now};
  return jsonEncode(all);
}

/// Whether linking an entry for [season] was offered already.
bool seasonAsked(String? kept, int season) =>
    (_kept(kept)['seasonsAsked'] as List?)?.contains(season) ?? false;

String withSeasonAsked(String? kept, int season) {
  final all = _kept(kept);
  all['seasonsAsked'] = {...?all['seasonsAsked'] as List?, season}.toList();
  return jsonEncode(all);
}
