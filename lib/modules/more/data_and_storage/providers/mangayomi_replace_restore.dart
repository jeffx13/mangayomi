import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart'
    show lookupPartOf;
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/mangayomi_backup_rows.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Puts what [rows] hold in place of what is here, inside the restore's
/// transaction. [currentSettings] are those of before it.
void replaceWithBackupRows(
  BackupRows rows, {
  required Map<String, int> sourceDecisions,
  required Settings? currentSettings,
}) {
  final BackupRows(
    :manga,
    :chapters,
    :categories,
    :trackPreferences,
    :history,
    :downloads,
    :settings,
    :extensions,
    :sourcePreferences,
    :sourceStringValues,
    :updates,
    :customButtons,
  ) = rows;
  // Rows hang on titles and chapters by ids, which mean nothing without the
  // file's own rows: here they are other titles'.
  final ownChapters = manga == null ? null : chapters;
  final ownTracks = manga == null ? null : rows.tracks;
  final ownHistory = ownChapters == null ? null : history;
  final ownDownloads = ownChapters == null ? null : downloads;
  final ownUpdates = ownChapters == null ? null : updates;

  // Only what the file holds is replaced: a backup made without the library or
  // the chapters must not wipe them.
  final previous = mangaRepository.getAll();
  final previousTitles = {for (final m in previous) m.id!: _titleKey(m)};
  final previousEpisodes = {
    for (final id in SeriesPicks.addedEpisodes)
      id: chapterRepository.findByIdSync(id)?.url,
  };
  if (categories != null) {
    if (manga == null) {
      // The titles here keep their ids of the categories here.
      addBackupCategories(categories);
    } else {
      categoryRepository.clearSync();
      categoryRepository.putAllSync(categories);
    }
  }
  if (manga != null) {
    if (categories == null) {
      final here = ExistingMangaIndex.of(previous);
      for (final m in manga) {
        m.categories = here.find(m)?.categories ?? [];
      }
    }
    for (final m in manga) {
      final bound = decidedSource(m, sourceDecisions);
      if (bound == null) continue;
      m
        ..sourceId = bound.id
        ..source = bound.name;
    }
    mangaRepository.clearSync();
    mangaRepository.putAllSync(manga);
  }
  if (ownChapters != null) {
    chapterRepository.clearSync();
    final mangaMap = {for (var m in mangaRepository.getAll()) m.id!: m};
    final chaptersToPut = <Chapter>[];
    for (var chapter in ownChapters) {
      final manga = mangaMap[chapter.mangaId];
      if (manga != null) {
        chapter.manga.value = manga;
        chaptersToPut.add(chapter);
      }
    }
    chapterRepository.putAllSync(chaptersToPut);
    for (var chapter in chaptersToPut) {
      chapter.manga.saveSync();
    }
  }

  final chapterMap = {for (var c in chapterRepository.getAll()) c.id!: c};

  if (ownDownloads != null) {
    downloadRepository.clearSync();
    final downloadsToPut = <Download>[];
    for (var download in ownDownloads) {
      final chapter = chapterMap[download.id];
      if (chapter != null) {
        download.chapter.value = chapter;
        downloadsToPut.add(download);
      }
    }
    downloadRepository.putAllSync(downloadsToPut);
    for (var download in downloadsToPut) {
      download.chapter.saveSync();
    }
  }

  if (ownHistory != null) {
    historyRepository.clearSync();
    final historyToPut = <History>[];
    for (var element in ownHistory) {
      final chapter = chapterMap[element.chapterId];
      if (chapter != null &&
          (element.mangaId == null || chapter.mangaId == element.mangaId)) {
        element.chapter.value = chapter;
        historyToPut.add(element);
      }
    }
    historyRepository.putAllSync(historyToPut);
    for (var element in historyToPut) {
      element.chapter.saveSync();
    }
  }

  if (ownUpdates != null) {
    updateRepository.clearSync();
    final chapterMapByKey = {
      for (var c in chapterMap.values) "${c.mangaId}_${c.name}": c,
    };
    final updatesToPut = <Update>[];
    for (var update in ownUpdates) {
      final matchingChapter =
          chapterMapByKey["${update.mangaId}_${update.chapterName}"];
      if (matchingChapter != null) {
        update.chapter.value = matchingChapter;
        updatesToPut.add(update);
      }
    }
    updateRepository.putAllSync(updatesToPut);
    for (var update in updatesToPut) {
      update.chapter.saveSync();
    }
  }

  if (ownTracks != null) {
    trackRepository.clearSync();
    final mangaIds = {for (final m in mangaRepository.getAll()) m.id};
    trackRepository.putAllSync([
      for (final t in ownTracks)
        if (mangaIds.contains(t.mangaId)) t,
    ]);
  }

  // Rows the backup lacks stay only where they still point at the same
  // title, chapter and name they did.
  if (manga != null) {
    final sameTitles = {
      for (final m in manga)
        if (previousTitles[m.id] == _titleKey(m)) m.id,
    };
    // The player keeps its choices by these ids, outside the database.
    SeriesPicks.keepOnly(
      title: sameTitles.contains,
      episode: (id) =>
          previousEpisodes[id] == chapterRepository.findByIdSync(id)?.url,
    );
    for (final id in previousTitles.keys) {
      if (!sameTitles.contains(id)) mangaRepository.onDeleted?.call(id);
    }
    if (ownChapters == null) {
      for (final c in chapterRepository.getAll()) {
        if (!sameTitles.contains(c.mangaId)) {
          chapterRepository.deleteSync(c.id!);
        }
      }
    }
    if (ownTracks == null) {
      for (final t in trackRepository.getAll()) {
        if (!sameTitles.contains(t.mangaId)) {
          trackRepository.deleteSync(t.id!);
        }
      }
    }
    if (ownHistory == null) {
      for (final h in historyRepository.getAll()) {
        final chapter = chapterRepository.findByIdSync(h.chapterId ?? -1);
        if (chapter == null ||
            (h.mangaId != null && chapter.mangaId != h.mangaId)) {
          historyRepository.deleteSync(h.id!);
        }
      }
    }
    if (ownUpdates == null) {
      for (final u in updateRepository.getAll()) {
        final chapter = chapterRepository.findByMangaIdAndName(
          u.mangaId,
          u.chapterName,
        );
        if (chapter == null) updateRepository.deleteSync(u.id!);
      }
    }
  }

  if (trackPreferences != null) {
    trackRepository.clearPreferencesSync();
    trackRepository.putAllPreferencesSync(trackPreferences);
  }
  if (extensions != null) {
    sourceRepository.clearSync();
    sourceRepository.putAllSync(extensions);
  }
  if (sourcePreferences != null) {
    sourcePreferenceRepository.clearSync();
    sourcePreferenceRepository.putAllSync(sourcePreferences);
  }
  if (sourceStringValues != null) {
    // The sign-ins, which no backup has, stay with the sources that do.
    final given = {for (final v in sourceStringValues) (v.sourceId, v.key)};
    final signIns = [
      for (final v in sourcePreferenceRepository.getAllStringValues())
        if (LnReaderPreferences.webStorage.contains(v.key) &&
            !given.contains((v.sourceId, v.key)) &&
            sourceRepository.getById(v.sourceId ?? -1) != null)
          v,
    ];
    sourcePreferenceRepository.clearStringValuesSync();
    sourcePreferenceRepository.putAllStringValuesSync(sourceStringValues);
    // As new rows: their numbers may be the file's by now.
    sourcePreferenceRepository.putAllStringValuesSync([
      for (final v in signIns) v..id = Isar.autoIncrement,
    ]);
  }
  if (settings != null) {
    settingsRepository.clearSync();
    settingsRepository.putAllSync(
      settings
          .map(
            (settings) => currentSettings == null
                ? settings
                : _keepDeviceSettings(
                    settings,
                    currentSettings,
                    brought: _broughtFrom(rows, currentSettings),
                    ownTitles: manga != null,
                    ownCategories: categories != null,
                  ),
          )
          .toList(),
    );
  }
  if (customButtons != null) {
    customButtonRepository.clearSync();
    customButtonRepository.putAllSync(customButtons);
  }
}

// The copy made before a restore takes back all that the restore brought.
Set<String> _broughtFrom(BackupRows rows, Settings current) => rows.safetyCopy
    ? newInstallKeys
    : rows.device == deviceKind
    ? notYetSet(current)
    : const {};

// Device settings and cookies stay but for [brought]; sign-ins are applied
// apart. What is kept by title or category id stays where the file has none.
Settings _keepDeviceSettings(
  Settings incoming,
  Settings current, {
  required Set<String> brought,
  required bool ownTitles,
  required bool ownCategories,
}) {
  final kept =
      keepLocalSettings(incoming, current, {
          ...deviceLocalSettingsKeys.difference(brought),
          if (!ownTitles) ...titleKeyedSettingsKeys,
          if (!ownCategories) ...categoryKeyedSettingsKeys,
        })
        ..lookupOptions =
            incoming.lookupOptions ??
            lookupPartOf(incoming.bookReaderOptions) ??
            current.lookupOptions;
  if ((incoming.cookiesList ?? []).isEmpty) {
    kept.cookiesList = current.cookiesList;
  }
  return kept;
}

String _titleKey(Manga manga) => '${manga.itemType.index}|${manga.link}';
