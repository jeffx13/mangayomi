import 'dart:convert';

/// JSON: the id by tracker, when each was taken `off` (negative: linked again)
/// and the `seasonsAsked`. [theirs], with what only [mine] knows.
String? joinTrackerIds(String? theirs, String? mine) {
  if (mine == null || mine == theirs) return theirs;
  final all = _read(theirs), own = _read(mine);
  final off = _times(all);
  for (final MapEntry(key: name, value: at) in _times(own).entries) {
    if (at.abs() > (off[name] ?? 0).abs()) off[name] = at;
  }
  final asked = {
    for (final kept in [all, own])
      if (kept['seasonsAsked'] case final List seasons) ...seasons,
  };
  final joined = jsonEncode({
    ...all,
    for (final MapEntry(:key, :value) in own.entries)
      if (!all.containsKey(key)) key: value,
    if (off.isNotEmpty) 'off': off,
    if (asked.isNotEmpty) 'seasonsAsked': asked.toList(),
  });
  // Their very text where it says it all: nothing is to be sent again then.
  return joined == jsonEncode(all) ? theirs : joined;
}

/// Empty for what no app of ours wrote.
Map<String, dynamic> _read(String? kept) {
  try {
    if (jsonDecode(kept ?? '{}') case final Map<String, dynamic> ids) {
      return ids;
    }
  } on FormatException {
    // Nothing to be known of it.
  }
  return {};
}

Map<String, int> _times(Map<String, dynamic> kept) => {
  if (kept['off'] case final Map off)
    for (final MapEntry(:key, :value) in off.entries)
      if (key is String && value is int) key: value,
};
