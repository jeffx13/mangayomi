import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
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

  Future<void> setRefreshing(bool refreshing) async {
    // The stored preference, not the cached one: it holds a token saved
    // since, and a preference signed out meanwhile must stay signed out.
    final stored = trackRepository.getPreferenceById(syncId!);
    if (stored == null) return;
    stored.refreshing = refreshing;
    await trackRepository.savePreference(stored);
    if (ref.mounted) state = stored;
  }

  Future<void> login(TrackPreference trackPreference) async {
    final previous = trackRepository.getPreferenceById(syncId!);
    await trackRepository.savePreference(trackPreference);
    if (previous != null && previous.username != trackPreference.username) {
      await _clearLibraryCache();
    }
    if (ref.mounted) state = trackPreference;
  }

  Future<void> logout() async {
    await trackRepository.deletePreference(syncId!);
    await _clearLibraryCache();
    if (ref.mounted) state = null;
  }

  Future<void> _clearLibraryCache() =>
      trackerLibraryCacheRepository.deleteByPrefix('$syncId-');

  void updateTrackManga(Track track, ItemType itemType) {
    final tra = trackRepository.getBySyncIdAndMangaId(syncId, track.mangaId);
    if (tra.isNotEmpty) {
      if (tra.first.mediaId != track.mangaId) {
        track.id = tra.first.id;
      }
    }

    trackRepository.save(
      track
        ..syncId = syncId
        ..itemType = itemType,
    );
  }

  void deleteTrackManga(Track track) {
    trackRepository.delete(track);
  }
}

@riverpod
class UpdateProgressAfterReadingState
    extends _$UpdateProgressAfterReadingState {
  @override
  bool build() {
    return settingsRepository.current.updateProgressAfterReading ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.updateProgressAfterReading = value);
  }
}
