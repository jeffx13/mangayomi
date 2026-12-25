import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:media_kit/media_kit.dart';

/// A chapter inside the file playing: its title, which may be empty, and
/// where it starts in milliseconds.
typedef ChapterMark = (String, int);

/// mpv's `chapter-list` as it reads back; nothing for what isn't one.
List<ChapterMark> parseChapterList(String json) {
  try {
    return [
      for (final chapter in jsonDecode(json) as List)
        (
          (chapter['title'] as String? ?? '').trim(),
          ((chapter['time'] as num) * 1000).round(),
        ),
    ];
  } catch (_) {
    return const [];
  }
}

/// Which of [marks] plays at [at].
int chapterAt(List<ChapterMark> marks, Duration at) {
  var current = 0;
  for (var i = 1; i < marks.length; i++) {
    if (marks[i].$2 > at.inMilliseconds) break;
    current = i;
  }
  return current;
}

/// Where chapter [index] of a file of [length] starts and ends.
(Duration, Duration) chapterSpan(
  List<ChapterMark> marks,
  int index,
  Duration length,
) => (
  // The first also has what comes before its mark.
  index == 0 ? Duration.zero : Duration(milliseconds: marks[index].$2),
  index + 1 < marks.length
      ? Duration(milliseconds: marks[index + 1].$2)
      : length,
);

/// Where Previous or Next goes from [at]: the start of the chapter after, or
/// of this one once well into it, else of the one before. Null past the ends.
Duration? chapterStep(
  List<ChapterMark> marks,
  Duration at, {
  required bool next,
}) {
  if (marks.isEmpty) return null;
  var index = chapterAt(marks, at);
  if (next) {
    index++;
  } else if (at.inMilliseconds - marks[index].$2 <= 3000) {
    index--;
  }
  if (index < 0 || index >= marks.length) return null;
  return Duration(milliseconds: marks[index].$2);
}

/// Whether playing, not a jump, took [from] to [to] into a later chapter.
bool ranIntoNextChapter(List<ChapterMark> marks, Duration from, Duration to) =>
    to > from &&
    to - from < const Duration(seconds: 5) &&
    chapterAt(marks, to) > chapterAt(marks, from);

/// The title of chapter [index], or its number when it has none.
String chapterName(AppLocalizations l10n, List<ChapterMark> marks, int index) =>
    marks[index].$1.isEmpty
    ? l10n.chapter_numbered(index + 1)
    : marks[index].$1;

/// The chapters of the sound-only file playing, which Previous and Next go by
/// before they go by episode.
class ChapterSteps {
  ChapterSteps({
    required this.marks,
    required this.current,
    required this.soundOnly,
    required this.player,
    this.remote,
    this.onRanOut,
  });

  final ValueNotifier<List<ChapterMark>> marks;
  final ValueNotifier<int?> current;
  final bool Function() soundOnly;
  final Player player;

  /// What plays instead of [player], as on a TV, or null.
  final RemotePlayback? Function()? remote;

  /// Playing, and no jump, went past the end of a chapter.
  final VoidCallback? onRanOut;

  Duration get _at => remote?.call()?.position ?? player.state.position;

  /// Where playback was last, to tell running into a chapter from a jump.
  Duration _heard = Duration.zero;

  /// Counts the files, so that one read late is not taken for the next.
  int _file = 0;

  late final Listenable changes = Listenable.merge([marks, current]);

  /// Reads a sound-only file's chapters, so that they show without mpv's
  /// scripts.
  Future<void> read() async {
    final platform = player.platform;
    if (!soundOnly() || platform is! NativePlayer) return;
    if (player.state.duration <= Duration.zero) return;
    final file = _file;
    final list = await platform.getProperty('chapter-list');
    if (file != _file) return;
    final all = parseChapterList(list);
    if (all.isEmpty) current.value = null;
    marks.value = all;
    follow(player.state.position);
  }

  /// Keeps the chapter playing.
  void follow(Duration position) {
    final all = chapters;
    final from = _heard;
    _heard = position;
    if (all.isEmpty) return;
    current.value = chapterAt(all, position);
    if (ranIntoNextChapter(all, from, position)) onRanOut?.call();
  }

  /// For another file in the same player.
  void clear() {
    _file++;
    current.value = null;
    marks.value = const [];
    _heard = Duration.zero;
  }

  /// The player closes: what is still being read is for no one.
  void close() => _file++;

  /// Empty for a video, whose chapters only mark the timeline.
  List<ChapterMark> get chapters => soundOnly() ? marks.value : const [];

  bool get apply => chapters.isNotEmpty;

  /// [chapterSpan] of the one at [at], or null without chapters.
  (Duration, Duration)? spanAt(Duration at, Duration length) =>
      apply ? chapterSpan(chapters, chapterAt(chapters, at), length) : null;

  /// The name of the chapter playing, or null without chapters.
  String? name(AppLocalizations l10n) {
    final all = chapters;
    final at = current.value;
    return at == null || at >= all.length ? null : chapterName(l10n, all, at);
  }

  /// Whether there is somewhere to go in the file: Previous can always start
  /// the chapter again.
  bool has({required bool next}) =>
      apply && (!next || chapterAt(chapters, _at) < chapters.length - 1);

  /// Goes to the chapter before or after; false when that is for the episode
  /// before or after.
  bool go({required bool next}) {
    final target = chapterStep(chapters, _at, next: next);
    if (target == null) return false;
    final away = remote?.call();
    away == null ? player.seek(target) : away.seek(target);
    return true;
  }
}
