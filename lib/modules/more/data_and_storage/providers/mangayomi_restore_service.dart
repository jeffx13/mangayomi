import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/mangayomi_backup_rows.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/mangayomi_merge_restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/mangayomi_replace_restore.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_invalidation.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_rules.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/source_accounts.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/restore_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/source_preference_repository.dart';
import 'package:mangayomi/repositories/source_repository.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';

class MangayomiRestoreService {
  const MangayomiRestoreService._();

  static Future<void> restore(
    Ref ref,
    Map<String, dynamic> backup, {
    bool merge = false,
    Map<String, bool> categoryDecisions = const {},
    Map<String, int> sourceDecisions = const {},
  }) async {
    final version = backup['version'];
    if (!["1", "2"].any((e) => e == version)) {
      throw localizedMessage((l10n) => l10n.backup_unrecognized);
    }
    if (!merge && backup[accountsLeftOut] is List) {
      keepOwnAccounts(backup, {
        'extensions': [for (final s in sourceRepository.getAll()) s.toJson()],
        'extensions_preferences': [
          for (final p in sourcePreferenceRepository.getAll()) p.toJson(),
        ],
        'extensions_string_preferences': [
          for (final v in sourcePreferenceRepository.getAllStringValues())
            v.toJson(),
        ],
        'settings': [settingsRepository.current.toJson()],
      });
    }

    final rows = BackupRows.of(backup);
    final currentSettings = settingsRepository.currentOrNull;
    Map<int, int>? titleIds;
    await restoreRepository.run(() {
      // Never replaced: a word saved since the backup stays.
      if (rows.words case final words?) _mergeWords(words);
      if (rows.readingDays case final days?) _mergeDays(days);
      if (merge) {
        titleIds = mergeBackupRows(
          rows,
          categoryDecisions: categoryDecisions,
          sourceDecisions: sourceDecisions,
        );
      } else {
        replaceWithBackupRows(
          rows,
          sourceDecisions: sourceDecisions,
          currentSettings: currentSettings,
        );
      }
    });
    _takePicks(rows, titleIds);
    // A download mark without its files here would show a chapter that won't
    // open.
    if (!merge && rows.manga != null) {
      final missing = <int>[];
      for (final download in downloadRepository.getAll()) {
        if (!(download.isDownload ?? false)) continue;
        final chapter = download.chapter.value;
        // A local archive is its own file, kept where it was added from.
        if (chapter?.manga.value?.isLocalArchive ?? false) continue;
        if (chapter == null || !await chapter.hasDownloadedFiles()) {
          missing.add(download.id!);
        }
      }
      if (missing.isNotEmpty) await downloadRepository.deleteAll(missing);
    }
    invalidateCommonRestoreState(
      ref,
      clearPendingChanges: !merge && rows.manga != null,
    );
  }

  /// The newer choices of a title win; in a Replace, where the file's ids are
  /// the ids here ([titleIds] null), the file's, as old as they are.
  static void _takePicks(BackupRows rows, Map<int, int>? titleIds) {
    final replace = titleIds == null;
    if (replace && rows.manga == null) return;
    final dated = replace
        ? null
        : restoredAt(syncs: syncPreferenceRepository.isConnected);
    final brought = {
      for (final pick in rows.picks)
        ?(replace ? pick.mangaId : titleIds[pick.mangaId]): pick,
    };
    for (final MapEntry(:key, :value) in brought.entries) {
      SeriesPicks.ofSource(key)
          .takeChoices(value.choices, value.at, replace: replace, dated: dated);
    }
    // Taking back a restore takes back what it chose, too.
    if (rows.safetyCopy) {
      for (final MapEntry(:key, :value) in SeriesPicks.changedSince(
        0,
      ).entries) {
        if (!brought.containsKey(key)) {
          value.takeChoices(const {}, value.changedAt ?? 0, replace: true);
        }
      }
    }
  }

  /// Never replaced either. A row only grows, so the larger one is the later.
  static void _mergeDays(List<ReadingDay> days) {
    final dated = restoredAt(syncs: syncPreferenceRepository.isConnected);
    for (final day in days) {
      if (day.clientId == null) continue;
      final existing = readingDayRepository.getByClientId(day.clientId!);
      if (existing != null && existing.seconds >= day.seconds) continue;
      readingDayRepository.putSync(
        day
          ..updatedAt = dated ?? day.updatedAt
          ..id = existing?.id ?? Isar.autoIncrement
          ..own = existing?.own ?? false,
      );
    }
  }

  static void _mergeWords(List<VocabularyWord> words) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final dated = restoredAt(syncs: syncPreferenceRepository.isConnected);
    for (final word in words) {
      final existing =
          (word.clientId == null
              ? null
              : vocabularyRepository.getByClientId(word.clientId!)) ??
          vocabularyRepository.find(word.word, word.sentence);
      var kept = word;
      var at = dated ?? word.updatedAt;
      if (existing != null) {
        if ((existing.updatedAt ?? 0) >= (word.updatedAt ?? 0)) {
          // Still its later review.
          if (!existing.takeProgress(word.progress, newer: false)) continue;
          kept = existing;
          at = now;
        } else {
          word
            ..id = existing.id
            ..clientId = existing.clientId ?? word.clientId;
          if (word.takeProgress(existing.progress, newer: false)) at = now;
        }
      }
      vocabularyRepository.putSync(kept..updatedAt = at);
    }
  }
}
