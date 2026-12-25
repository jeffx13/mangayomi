import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// The series listed by chapter number rather than by the source's titles.
class ChapterNumberDisplay extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    ref.watch(settingsRowProvider);
    return {...?settingsRepository.current.chapterNumberDisplayMangaIds};
  }

  void set(int mangaId, {required bool byNumber}) {
    final next = {...state};
    byNumber ? next.add(mangaId) : next.remove(mangaId);
    if (next.length == state.length) return;
    state = next;
    settingsRepository.update(
      (s) => s.chapterNumberDisplayMangaIds = next.toList(),
    );
  }
}

final chapterNumberDisplayProvider =
    NotifierProvider<ChapterNumberDisplay, Set<int>>(ChapterNumberDisplay.new);

/// [nameOfChapter], or the number when [byNumber] and the name holds one; an
/// episode only numbered takes its title from [web].
String chapterDisplayName(
  Chapter chapter,
  Manga manga,
  AppLocalizations l10n, {
  required bool byNumber,
  EpisodeDetail? web,
}) {
  if (!byNumber) {
    return webEpisodeName(manga.name ?? '', chapter, web, l10n.localeName) ??
        nameOfChapter(chapter, manga, l10n);
  }
  final (_, number) = ChapterRecognition().seasonAndNumberOf(
    manga.name ?? '',
    chapter,
  );
  return number == null || number < 0
      ? nameOfChapter(chapter, manga, l10n)
      : numberedChapter(manga, number, l10n);
}
