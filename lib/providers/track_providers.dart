import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'track_providers.g.dart';

@riverpod
class Tracks extends _$Tracks {
  @override
  TrackPreference? build({required int? syncId}) {
    return trackRepository.getPreferenceById(syncId!);
  }

  Future<void> login(TrackPreference trackPreference) async {
    final previous = trackRepository.getPreferenceById(syncId!);
    await trackRepository.savePreference(trackPreference);
    if (previous != null && previous.username != trackPreference.username) {
      await _clearLibraryCache();
    }
    if (ref.mounted) state = trackPreference;
    if (previous == null) {
      await linkBySourceIds(mangaRepository.getFavorites());
    }
  }

  Future<void> logout() async {
    await trackRepository.deletePreference(syncId!);
    await _clearLibraryCache();
    if (ref.mounted) state = null;
  }

  Future<void> _clearLibraryCache() =>
      trackerLibraryCacheRepository.deleteByTracker(syncId!);

  Future<void> updateTrackManga(Track track, ItemType itemType) {
    // A title has one link with this tracker for a season: the new match takes
    // its row, under the id other devices know it by.
    final old = trackRepository.findBySyncIdAndMangaId(
      syncId,
      track.mangaId,
      season: track.season,
    );
    if (old != null) {
      track
        ..id = old.id
        ..clientId = old.clientId;
    }

    return trackRepository.save(
      track
        ..syncId = syncId
        ..itemType = itemType,
    );
  }
}

@riverpod
class UpdateProgressAfterReadingState
    extends _$UpdateProgressAfterReadingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.updateProgressAfterReading ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.updateProgressAfterReading = value);
  }
}
