import 'package:mangayomi/services/subtitles/subtitle_names.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';

final _partial = RegExp(
  r'(?<![a-z])(forced|foreign|signs)(?![a-z])|annotation|剪辑|预告|速看|花絮',
  caseSensitive: false,
);

Set<String> _words(String text) => text
    .toLowerCase()
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((w) => w.isNotEmpty)
    .toSet();

/// Ranks [hit] for [ask], and false where it is of another episode or a
/// language nobody wants. [before] is the file taken for the series last time.
bool rankSubtitle(
  SubtitleHit hit,
  SubtitleAsk ask, {
  ({String source, String pattern})? before,
}) {
  final at = ask.languages.indexOf(hit.language);
  if (at < 0) return false;
  var score = 100 - 20.0 * at;
  final q = ask.episode;
  if (!q.film && q.episode != null) {
    final (season, episode) = numbersIn(hit.name);
    if (episode != null && episode != q.episode) return false;
    if (season != null &&
        season != q.season &&
        !(season == 1 && q.episode! > 30)) {
      return false;
    }
    // Asked by name, a file has to say the episode; asked by number, not.
    if (episode == null &&
        (hit.source == SubtitleSourceId.xunlei ||
            hit.source == SubtitleSourceId.kitsunekko)) {
      return false;
    }
    hit.saysEpisode = episode != null;
    if (episode != null) score += 8;
    if (season == q.season) score += 3;
  }
  if (q.fileName.isNotEmpty) {
    final a = _words(hit.name), b = _words(q.fileName);
    final union = a.union(b).length;
    final alike = union == 0 ? 0.0 : a.intersection(b).length / union;
    score += 10 * alike;
  }
  final video = ask.length?.inSeconds ?? 0;
  if (video > 0 && hit.lengthMs != null) {
    // A file ends with its last line, before the video does.
    final part = hit.lengthMs! / 1000 / video;
    hit.lengthFits = part > 0.85 && part <= 1.02;
    if (hit.lengthFits) score += 6;
    if (part > 1.02 || part < 0.5) score -= 15;
  }
  if (_partial.hasMatch(hit.name)) score -= 12;
  if (hit.hearingImpaired) score -= 1;
  if (hit.downloads case final count?) score += '$count'.length * 0.4;
  if (hit.format == 'ass' || hit.format == 'ssa') score += 0.5;
  if (before != null &&
      before.pattern.isNotEmpty &&
      originPattern(hit.name) == before.pattern) {
    hit.sameRelease = true;
    score += hit.source.name == before.source ? 12 : 8;
  }
  hit.score = score;
  return true;
}
