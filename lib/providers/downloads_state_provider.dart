import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/download_work.dart';
import 'package:mangayomi/services/download_manager/download_limits.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as path;
part 'downloads_state_provider.g.dart';

@riverpod
class OnlyOnWifiState extends _$OnlyOnWifiState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadOnlyOnWifi ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.downloadOnlyOnWifi = value);
  }
}

/// 0 is no limit.
@riverpod
class DownloadRoomState extends _$DownloadRoomState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadRoomGb ?? 0;
  }

  void set(int gb) {
    state = gb;
    settingsRepository.update((s) => s.downloadRoomGb = gb);
  }
}

/// Whether downloads that start by themselves wait for their hours, and the
/// minutes of the day those are from and to.
@riverpod
class DownloadHoursState extends _$DownloadHoursState {
  @override
  ({bool only, int from, int to}) build() {
    ref.watch(settingsRowProvider);
    final settings = settingsRepository.current;
    final (from, to) = downloadHours(settings);
    return (only: settings.downloadAtHoursOnly ?? false, from: from, to: to);
  }

  void set({bool? only, int? from, int? to}) {
    state = (
      only: only ?? state.only,
      from: from ?? state.from,
      to: to ?? state.to,
    );
    settingsRepository.update(
      (s) => s
        ..downloadAtHoursOnly = state.only
        ..downloadHoursFrom = state.from
        ..downloadHoursTo = state.to,
    );
  }
}

@riverpod
class SaveAsCBZArchiveState extends _$SaveAsCBZArchiveState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.saveAsCBZArchive ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.saveAsCBZArchive = value);
  }
}

@riverpod
class DeleteDownloadAfterReadingState
    extends _$DeleteDownloadAfterReadingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.deleteDownloadAfterReading ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.deleteDownloadAfterReading = value);
  }
}

@riverpod
class DownloadLocationState extends _$DownloadLocationState {
  @override
  (String, String) build() {
    ref.watch(settingsRowProvider);
    _refresh();
    return ("", settingsRepository.current.downloadLocation ?? "");
  }

  Future<void> set(String location) async {
    settingsRepository.update((s) {
      s.earlierDownloadLocations = earlierLocationsAfterMove(
        s.earlierDownloadLocations ?? const [],
        from: s.downloadLocation ?? '',
        to: location,
      );
      s.downloadLocation = location;
    });
    final defaultPath = await _defaultPath();
    if (ref.mounted) state = (defaultPath, location);
  }

  Future<void> _refresh() async {
    final defaultPath = await _defaultPath();
    if (!ref.mounted) return;
    state = (defaultPath, settingsRepository.current.downloadLocation ?? "");
  }

  Future<String> _defaultPath() async => path.join(
    (await StorageProvider().getDefaultDirectory())!.path,
    'downloads',
  );
}

@riverpod
class ConcurrentDownloadsState extends _$ConcurrentDownloadsState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.concurrentDownloads ?? 2;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) settingsRepository.update((s) => s.concurrentDownloads = value);
  }
}

@riverpod
class AllowConcurrentDownloadsState extends _$AllowConcurrentDownloadsState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.allowConcurrentDownloads ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.allowConcurrentDownloads = value);
  }
}

@riverpod
class DownloadDelaySecondsState extends _$DownloadDelaySecondsState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadDelaySeconds ?? 0;
  }

  /// [end] saves it; while a slider moves, only the screen follows.
  void set(int value, {bool end = true}) {
    state = value;
    if (end) settingsRepository.update((s) => s.downloadDelaySeconds = value);
  }
}

@riverpod
class DownloadNewChaptersState extends _$DownloadNewChaptersState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadNewChapters ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.downloadNewChapters = value);
  }
}

@riverpod
class DownloadNewChaptersCategoriesState
    extends _$DownloadNewChaptersCategoriesState {
  @override
  List<int> build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadNewChaptersCategories ?? const [];
  }

  void set(List<int> value) {
    state = value;
    settingsRepository.update((s) => s.downloadNewChaptersCategories = value);
  }
}

@riverpod
class DownloadNewChaptersExcludedCategoriesState
    extends _$DownloadNewChaptersExcludedCategoriesState {
  @override
  List<int> build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadNewChaptersExcludedCategories ??
        const [];
  }

  void set(List<int> value) {
    state = value;
    settingsRepository.update(
      (s) => s.downloadNewChaptersExcludedCategories = value,
    );
  }
}

@riverpod
class DownloadAheadWhileReadingState extends _$DownloadAheadWhileReadingState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadAheadWhileReading ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.downloadAheadWhileReading = value);
  }
}

@riverpod
class DownloadAheadWhileWatchingState
    extends _$DownloadAheadWhileWatchingState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadAheadWhileWatching ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.downloadAheadWhileWatching = value);
  }
}

@riverpod
class DeleteAfterReadingSlotState extends _$DeleteAfterReadingSlotState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.deleteAfterReadingSlot ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.deleteAfterReadingSlot = value);
  }
}

@riverpod
class DeleteBookmarkedAfterReadingState
    extends _$DeleteBookmarkedAfterReadingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.deleteBookmarkedAfterReading ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.deleteBookmarkedAfterReading = value);
  }
}

@riverpod
class DownloadVideoQualityState extends _$DownloadVideoQualityState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.downloadVideoQuality ?? 0;
  }

  void set(int value) {
    state = value;
    settingsRepository.update((s) => s.downloadVideoQuality = value);
  }
}

@riverpod
class KeepScreenOnWhileDownloadingState
    extends _$KeepScreenOnWhileDownloadingState {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.keepScreenOnWhileDownloading ?? false;
  }

  Future<void> set(bool value) async {
    state = value;
    await settingsRepository.update(
      (s) => s.keepScreenOnWhileDownloading = value,
    );
    DownloadWork.instance.syncKeepAwake();
  }
}
