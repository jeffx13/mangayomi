import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/title/widgets/audio_rows.dart';
import 'package:mangayomi/utils/duration_text.dart';

/// How many files where a length is not known.
String audioTitleLength(AppLocalizations l10n, Iterable<Chapter> chapters) {
  final total = totalLength(chapters);
  return total == null
      ? l10n.n_files(chapters.length)
      : listeningTime(l10n, total);
}

/// The page's count: once part of it is heard, what is left of the whole.
String audioTitleProgress(AppLocalizations l10n, Iterable<Chapter> chapters) {
  final length = audioTitleLength(l10n, chapters);
  final at = audioHeard(chapters);
  if (at == null || at.heard < const Duration(minutes: 1)) return length;
  final left = at.whole - at.heard;
  return left <= Duration.zero
      ? length
      : l10n.audio_left_of_total(listeningTime(l10n, left), length);
}

/// null while the length is not known.
List<String>? audioFileMeta(AppLocalizations l10n, Chapter chapter) {
  final length = totalLength([chapter]);
  if (length == null) return null;
  return [listeningTime(l10n, length), ?audioTimeLeft(l10n, chapter)];
}
