import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/player/mixins/anime_episode_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_orientation_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_session_mixin.dart';
import 'package:mangayomi/modules/player/player_session.dart';
import 'package:mangayomi/modules/player/utils/always_on_top.dart';
import 'package:mangayomi/modules/player/utils/player_lock.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';

/// A book that plays on with its page closed: what leaving takes along, what
/// the small bar shows and does, and coming back.
mixin AnimeKeptMixin
    on
        riv.ConsumerState<AnimeStreamPage>,
        AlwaysOnTopStateMixin<AnimeStreamPage>,
        AnimePlayerSessionMixin,
        AnimePlayerOrientationMixin<AnimeStreamPage>,
        AnimePlayerBackgroundMixin<AnimeStreamPage>,
        AnimeEpisodeMixin
    implements SessionPlayer {
  // Kept for dispose, where ref no longer answers.
  late final ListeningMemoryNotifier _memory;
  late final _shown = Listenable.merge([
    position,
    total,
    fetchingFile,
    playbackFailure,
    fileChapters.changes,
    cast,
  ]);
  StreamSubscription<bool>? _playing;

  /// Told to end: what is still on its way writes nothing more.
  bool _finished = false;

  void startKept() {
    _memory = ref.read(listeningMemoryProvider.notifier);
    widget.session.attach(this);
    _shown.addListener(_changed);
    _playing = player.stream.playing.listen((playing) {
      if (playing) rememberHeard();
      _changed();
    });
  }

  void stopKept() {
    _shown.removeListener(_changed);
    unawaited(_playing?.cancel());
    widget.session.detach(this);
    VolumeKeys.sounds(widget.session, on: false);
    if (soundOnly) scheduleMicrotask(forget);
  }

  void _changed() {
    if (!kept) return;
    // A TV has buttons of its own.
    VolumeKeys.sounds(widget.session, on: playing && !cast.active);
    widget.session.changed();
  }

  /// The file this player's bar is kept with.
  int? _remembered;

  /// The small bar is there again at the next start, however the app ends.
  @override
  void rememberHeard({Chapter? next}) {
    if (isTv || streamController.incognitoMode) return;
    if (soundOnly) {
      final id = _remembered = (next ?? episode).id!;
      _memory.keepLast((chapterId: id, place: const {}));
    } else if (sound == false) {
      _memory.forgetBook();
    }
  }

  @override
  void forget() => _memory.forget(_remembered ?? episode.id!);

  @override
  void saveProgress({bool history = false}) {
    if (!_finished) super.saveProgress(history: history);
  }

  // Without a page, a pause may be the last that is heard of it.
  @override
  void saveProgressNow({bool history = false}) =>
      super.saveProgressNow(history: history || kept && !playing);

  /// Whether Back leaves the book playing. One that is paused ends with its
  /// page, as a video does.
  @override
  bool get goesOnWithoutPage =>
      !isTv && sound == true && PlayerSession.home != null && playing;

  @override
  bool leavePage() {
    if (!goesOnWithoutPage) return false;
    letGoOfPage();
    saveProgress(history: true);
    if (!isDesktop) stopOrientation();
    unpinWindow();
    idleOnDiscord();
    restoreSystemUI();
    // The page may be closed by the router's build, and is not kept yet.
    scheduleMicrotask(() {
      playerLocked.value = false;
      _changed();
    });
    return true;
  }

  @override
  void showAgain(Chapter wanted) {
    if (!mounted) return;
    VolumeKeys.sounds(widget.session, on: false);
    // A chapter tapped on the title's page plays; a word's place only goes
    // there.
    final tapped = tappedPlace?.$1 == wanted.id ? tappedPlace?.$2 : null;
    if (tapped != null) tappedPlace = null;
    final place = tapped ?? timeOfPlace(takePendingPlace(wanted.id));
    if (wanted.id != episode.id) {
      if (place != null) {
        AnimePlayerSessionMixin.startsAt = (wanted.id!, place);
      }
      goToEpisode(wanted);
      return;
    }
    if (place != null) {
      cast.active ? cast.seek(place) : unawaited(player.seek(place));
    }
    if (tapped != null && !cast.active) unawaited(player.play());
    backgroundBackInSight();
  }

  @override
  void finish({required bool save}) {
    if (save) saveProgress(history: true);
    _finished = true;
    cast.active ? cast.pause() : unawaited(player.pause());
    // Now, not as it is disposed of: with the phone locked nothing is built.
    stopBackground();
  }

  @override
  bool get playing =>
      loading || (cast.active ? cast.playing : player.state.playing);

  @override
  bool get loading => fetchingFile.value;

  @override
  String? get part => fileChapters.name(context.l10n);

  @override
  double? get progress {
    final length = total.value ?? Duration.zero;
    final (start, end) =
        fileChapters.spanAt(position.value, length) ?? (Duration.zero, length);
    if (end <= start) return null;
    return ((position.value - start).inMilliseconds /
            (end - start).inMilliseconds)
        .clamp(0, 1);
  }

  @override
  String? get notice => switch (playbackFailure.value) {
    null => null,
    (:final said, :final reason, retry: _, other: _, playOther: _) =>
      said ?? reason,
  };

  @override
  void toggle() {
    if (loading) {
      stopFetching();
      return;
    }
    if (cast.active) return cast.toggle();
    final failed = playbackFailure.value;
    // The next file that did not come is asked for by Play itself.
    if (failed != null && !player.state.playing && !nextFailed) {
      return failed.retry();
    }
    unawaited(player.playOrPause());
  }

  @override
  void skipBack() {
    final by = Duration(
      seconds: -ref.read(defaultDoubleTapToSkipLengthStateProvider),
    );
    cast.active ? cast.skip(by) : unawaited(player.seekClamped(by));
  }

  /// Another sound takes over: a book read aloud, or a video.
  @override
  void backgroundReplaced() => widget.session.end();
}
