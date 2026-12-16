import 'package:flutter_riverpod/misc.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'anime_player_controller_provider.g.dart';

final fullscreenProvider = StateProvider<bool>(() => false);

@riverpod
class AnimeStreamController extends _$AnimeStreamController
    with ChapterControllerMixin {
  @override
  KeepAliveLink build({required Chapter episode}) {
    _sessionEpisode = chapterRepository.resolveForReading(episode);
    ref.onDispose(chapterRepository.retainForReading(this.episode));
    _keepAliveLink = ref.keepAlive();
    return _keepAliveLink!;
  }

  Chapter? _sessionEpisode;
  @override
  Chapter get episode => _sessionEpisode ?? super.episode;

  KeepAliveLink? _keepAliveLink;
  KeepAliveLink? get keepAliveLink => _keepAliveLink;

  // Bridge the mixin's `chapter` contract to the `episode` build parameter.
  @override
  Chapter get chapter => episode;

  // Keep incognitoMode as a final field (read once, not on every access).
  @override
  final bool incognitoMode = settingsRepository.current.incognitoMode!;

  // ---------------------------------------------------------------------------
  // Anime-flavoured aliases (preserve the existing public API)
  // ---------------------------------------------------------------------------

  (int, bool) getEpisodeIndex() => getChapterIndex();

  Chapter getPrevEpisode() => getPrevChapter();
  Chapter getNextEpisode() => getNextChapter();

  bool get hasPreviousEpisode => hasPreviousChapter;
  bool get hasNextEpisode => hasNextChapter;

  int getEpisodesLength(bool isInFilterList) =>
      getChaptersLength(isInFilterList);

  // ---------------------------------------------------------------------------
  // Playback position
  // ---------------------------------------------------------------------------

  Duration getCurrentPosition() {
    if (incognitoMode) return Duration.zero;
    final position = int.tryParse(episode.lastPageRead ?? '') ?? 0;
    final total = int.tryParse(episode.duration ?? '') ?? 0;
    // An episode marked unread after it ended resumed at its end, ended at
    // once and played the next.
    if (total > 0 && position >= total - 10000) return Duration.zero;
    return Duration(milliseconds: position);
  }

  // A finished viewing keeps its start as the position and saves no more.
  bool _viewingFinished = false;

  void setCurrentPosition(
    Duration duration,
    Duration? totalDuration, {
    bool save = false,
  }) {
    if (_viewingFinished || incognitoMode) return;
    final markEpisodeAsSeenType = ref.read(markEpisodeAsSeenTypeStateProvider);
    final isWatch =
        totalDuration != null &&
            totalDuration != Duration.zero &&
            duration != Duration.zero
        ? duration.inSeconds >=
              ((totalDuration.inSeconds * markEpisodeAsSeenType) / 100).ceil()
        : false;
    if (isWatch || save) {
      final ep = episode;
      final wasRead = ep.isRead ?? false;
      _viewingFinished = isWatch;
      ep.isRead = wasRead || isWatch;
      ep.lastPageRead = isWatch ? '0' : duration.inMilliseconds.toString();
      if (totalDuration != null && totalDuration > Duration.zero) {
        ep.duration = totalDuration.inMilliseconds.toString();
      }
      ep.updatedAt = DateTime.now().millisecondsSinceEpoch;
      chapterRepository.saveProgress(ep);
      if (isWatch && !wasRead) {
        episode.updateTrackChapterRead(ref);
        // Not now: the player still has the file open.
        queueDeleteAfterReading(ep);
      }
    }
  }

  /// Persists the final playback state before the player route is replaced,
  /// and returns whether the episode ended. Some backends emit `completed`
  /// before their final position event, so [reached] within 10 s of the
  /// total, or past the watched mark, ends it at the total; a stream that
  /// broke off before that keeps the position it reached.
  Future<bool> completeEpisode(
    Duration totalDuration, {
    Duration? reached,
    int elapsedSeconds = 0,
  }) async {
    final percent = ref.read(markEpisodeAsSeenTypeStateProvider);
    final ended =
        reached == null ||
        totalDuration <= Duration.zero ||
        reached >= totalDuration - const Duration(seconds: 10) ||
        reached.inSeconds * 100 >= totalDuration.inSeconds * percent;
    if (incognitoMode) return ended;
    final completedPosition = !ended
        ? reached
        : totalDuration > Duration.zero
        ? totalDuration
        : Duration(milliseconds: int.tryParse(episode.lastPageRead ?? '') ?? 0);
    setCurrentPosition(completedPosition, totalDuration, save: true);
    await setHistoryUpdate(elapsedSeconds: elapsedSeconds);
    return ended;
  }

  // ---------------------------------------------------------------------------
  // AniSkip
  // ---------------------------------------------------------------------------

  (int, int)? _getTrackId() {
    final malId = trackRepository.getMediaIdBySyncAndManga(
      1,
      episode.manga.value!.id!,
    );
    final aniId = trackRepository.getMediaIdBySyncAndManga(
      2,
      episode.manga.value!.id!,
    );
    return switch (malId) {
      != null => (malId, 1),
      == null => switch (aniId) {
        != null => (aniId, 2),
        _ => null,
      },
      _ => null,
    };
  }

  Future<List<Results>?> getAniSkipResults(
    Function(List<Results>) result, {
    Duration episodeDuration = Duration.zero,
  }) async {
    final episodeLength = episodeDuration.inSeconds.toDouble();
    await Future.delayed(const Duration(milliseconds: 300));
    final id = _getTrackId();
    if (id != null) {
      final res = await ref
          .read(aniSkipProvider.notifier)
          .getResult(
            id,
            ChapterRecognition().episodeNumberOf(
              episode.manga.value!.name!,
              episode,
            ),
            episodeLength,
          );
      result.call(res ?? []);
      return res;
    }
    return null;
  }
}
