import 'package:flutter_riverpod/misc.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'anime_player_controller_provider.g.dart';

final fullscreenProvider = StateProvider<bool>(() => false);

/// Where [episode] was left; its beginning once it ended.
Duration keptPlaceOf(Chapter episode) {
  final position = int.tryParse(episode.lastPageRead ?? '') ?? 0;
  final total = int.tryParse(episode.duration ?? '') ?? 0;
  // An episode marked unread after it ended resumed at its end, ended at
  // once and played the next.
  if (total > 0 && position >= total - 10000) return Duration.zero;
  return Duration(milliseconds: position);
}

@riverpod
class AnimeStreamController extends _$AnimeStreamController
    with ChapterControllerMixin {
  @override
  KeepAliveLink build({required Chapter episode}) {
    _sessionEpisode = chapterRepository.resolveForReading(episode);
    ref.onDispose(chapterRepository.retainForReading(this.episode));
    _around = null;
    if (this.episode.mangaId case final mangaId?) {
      // What the order goes by: the list, its filters, what is downloaded.
      final changes = [
        for (final change in [
          chapterRepository.watchNamesByMangaId(mangaId),
          settingsRepository.watch(),
          downloadRepository.watchDownloadedChanges(),
        ])
          change.listen((_) => _around = null),
      ];
      ref.onDispose(() {
        for (final change in changes) {
          change.cancel();
        }
      });
    }
    _keepAliveLink = ref.keepAlive();
    return _keepAliveLink!;
  }

  Chapter? _sessionEpisode;
  @override
  Chapter get episode => _sessionEpisode ?? super.episode;

  @override
  bool get listens => true;

  KeepAliveLink? _keepAliveLink;
  KeepAliveLink? get keepAliveLink => _keepAliveLink;

  // Bridge the mixin's `chapter` contract to the `episode` build parameter.
  @override
  Chapter get chapter => episode;

  // Not kept: a book plays on while the setting is changed. A trailer leaves no
  // trace either.
  @override
  bool get incognitoMode =>
      settingsRepository.current.incognitoMode! || (episode.isTrailer ?? false);

  /// Worked out once: putting a long series in order takes a while, and the
  /// controls ask with every drag.
  ({Chapter? previous, Chapter? next})? _around;
  ({Chapter? previous, Chapter? next}) get _neighbours =>
      _around ??= readNeighbours();

  @override
  Future<void> setHistoryUpdate({
    int elapsedSeconds = 0,
    Chapter? of,
    bool glance = false,
    int characters = 0,
    int words = 0,
  }) async {
    // A file played from Files stays out of History and Continue.
    if (isOpenedVideo(episode.manga.value)) return;
    await super.setHistoryUpdate(
      elapsedSeconds: elapsedSeconds,
      of: of,
      glance: glance,
      characters: characters,
      words: words,
    );
  }

  Chapter getPrevEpisode() => _neighbours.previous!;
  Chapter getNextEpisode() => _neighbours.next!;

  bool get hasPreviousEpisode => _neighbours.previous != null;
  bool get hasNextEpisode => _neighbours.next != null;

  Duration getCurrentPosition() =>
      incognitoMode ? Duration.zero : keptPlaceOf(episode);

  // A finished viewing keeps its start as the position, until it is played on
  // from before its end.
  bool _viewingFinished = false;

  /// Sound alone counts as watched at its end only: at the watched mark hours
  /// of an audiobook are left, and its place would be forgotten.
  bool _isWatched(Duration at, Duration total, {required bool soundOnly}) =>
      soundOnly
      ? at >= total - const Duration(seconds: 10)
      : at.inSeconds * 100 >=
            total.inSeconds * ref.read(markEpisodeAsSeenTypeStateProvider);

  void setCurrentPosition(
    Duration duration,
    Duration? totalDuration, {
    bool save = false,
    bool soundOnly = false,
  }) {
    if (incognitoMode) return;
    final placed =
        totalDuration != null &&
        totalDuration != Duration.zero &&
        duration != Duration.zero;
    final isWatch =
        placed && _isWatched(duration, totalDuration, soundOnly: soundOnly);
    if (_viewingFinished) {
      if (isWatch || !placed) return;
      _viewingFinished = false;
    }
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

  /// Some backends say completed before the last position, so [reached] near
  /// the total ends it; a stream that broke off keeps its place.
  Future<bool> completeEpisode(
    Duration totalDuration, {
    Duration? reached,
    int elapsedSeconds = 0,
    bool soundOnly = false,
  }) async {
    final ended =
        reached == null ||
        totalDuration <= Duration.zero ||
        reached >= totalDuration - const Duration(seconds: 10) ||
        _isWatched(reached, totalDuration, soundOnly: soundOnly);
    if (incognitoMode) return ended;
    final completedPosition = !ended
        ? reached
        : totalDuration > Duration.zero
        ? totalDuration
        : Duration(milliseconds: int.tryParse(episode.lastPageRead ?? '') ?? 0);
    setCurrentPosition(
      completedPosition,
      totalDuration,
      save: true,
      soundOnly: soundOnly,
    );
    await setHistoryUpdate(elapsedSeconds: elapsedSeconds);
    return ended;
  }
}
