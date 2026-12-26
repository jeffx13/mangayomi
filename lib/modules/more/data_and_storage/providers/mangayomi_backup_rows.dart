import 'package:collection/collection.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_rules.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The rows of a backup, all read before a restore changes anything. A list
/// the file lacks is null.
class BackupRows {
  BackupRows.of(Map<String, dynamic> backup)
    : manga = backupManga(backup),
      chapters = backupChapters(backup),
      categories = backupCategories(backup),
      tracks = (backup["tracks"] as List?)
          ?.map((e) => Track.fromJson(e)..itemType = convertToItemType(e))
          .toList(),
      trackPreferences = (backup["trackPreferences"] as List?)
          ?.map((e) => TrackPreference.fromJson(e))
          .toList(),
      history = (backup["history"] as List?)
          ?.map((e) => History.fromJson(e)..itemType = convertToItemType(e))
          .toList(),
      downloads = (backup["downloads"] as List?)
          ?.map((e) => Download.fromJson(e))
          .toList(),
      settings = (backup["settings"] as List?)
          ?.map((e) => Settings.fromJson(e))
          .toList(),
      extensions = (backup["extensions"] as List?)
          ?.map((e) => Source.fromJson(e)..itemType = convertToItemType(e))
          .toList(),
      sourcePreferences = (backup["extensions_preferences"] as List?)
          ?.map((e) => SourcePreference.fromJson(e))
          .toList(),
      sourceStringValues = (backup["extensions_string_preferences"] as List?)
          ?.map((e) => SourcePreferenceStringValue.fromJson(e))
          .toList(),
      updates = (backup["updates"] as List?)
          ?.map((e) => Update.fromJson(e))
          .toList(),
      customButtons = (backup["customButtons"] as List?)
          ?.map((e) => CustomButton.fromJson(e))
          .toList(),
      words = (backup["words"] as List?)
          ?.map((e) => VocabularyWord.fromJson(e))
          .toList(),
      picks = [
        for (final row in backup["seriesPicks"] as List? ?? const [])
          (
            mangaId: row['mangaId'] as int,
            at: row['at'] as int? ?? 0,
            choices: row['choices'] as Map,
          ),
      ],
      readingDays = (backup["readingDays"] as List?)
          ?.map((e) => ReadingDay.fromJson(e))
          .toList(),
      safetyCopy = backup['safetyCopy'] == true,
      device = backup['device'] ?? deviceKind;

  final List<Manga>? manga;
  final List<Chapter>? chapters;
  final List<Category>? categories;
  final List<Track>? tracks;
  final List<TrackPreference>? trackPreferences;
  final List<History>? history;
  final List<Download>? downloads;
  final List<Settings>? settings;
  final List<Source>? extensions;
  final List<SourcePreference>? sourcePreferences;
  final List<SourcePreferenceStringValue>? sourceStringValues;
  final List<Update>? updates;
  final List<CustomButton>? customButtons;
  final List<VocabularyWord>? words;
  final List<ReadingDay>? readingDays;

  /// The titles' choices, by the file's ids of them.
  final List<({int mangaId, int at, Map choices})> picks;

  /// The copy made before a restore, which takes back all it brought.
  final bool safetyCopy;

  /// The kind of device that made the file; an unmarked one counts as this.
  final Object device;
}

/// Adds those whose name is new here; returns the id here of each of the file's
/// ids. Those [decisions] turns down get none.
Map<int, int> addBackupCategories(
  List<Category> categories, [
  Map<String, bool> decisions = const {},
]) {
  final dated = restoredAt(syncs: syncPreferenceRepository.isConnected);
  final here = <int, int>{};
  final existingCategories = categoryRepository.getAll();
  for (final category in categories) {
    final oldId = category.id;
    final existing = existingCategories.firstWhereOrNull(
      (c) => c.name == category.name && c.forItemType == category.forItemType,
    );
    if (decisions[category.name] == false) continue;
    if (existing != null) {
      if (oldId != null) here[oldId] = existing.id!;
      continue;
    }
    category.id = null;
    category.updatedAt = dated ?? category.updatedAt;
    categoryRepository.putSync(category);
    if (oldId != null) here[oldId] = category.id!;
  }
  return here;
}

/// The installed source picked to stand in for the one [manga] names.
Source? decidedSource(Manga manga, Map<String, int> decisions) {
  final id = decisions[manga.source ?? "Unknown"];
  return id == null ? null : sourceRepository.getById(id);
}
