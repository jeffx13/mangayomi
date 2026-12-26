import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/services/get_video_list.dart';

/// What [getVideoListProvider] answers: the videos, whether they are files of
/// this device, the torrents behind them and mpv's config folder.
typedef VideoList = (List<vid.Video>, bool, List<String>, Directory?);

/// The videos of another episode, asked for before its turn: before the one
/// playing ends, or to go on to it while off screen.
class VideosAhead {
  VideosAhead(this._ref);

  final riv.WidgetRef _ref;

  /// The episode whose videos an open player asked for, and when.
  static (Chapter, DateTime)? _handed;

  /// That very object for the page of [id], as the videos are kept under it.
  static Chapter? handedTo(int id) => switch (_handed) {
    (final next, final at)
        when next.id == id && playerClock().difference(at) < _kept =>
      next,
    _ => null,
  };

  (Chapter, riv.ProviderSubscription<Future<VideoList>>)? _asked;
  DateTime? _askedAt;

  /// Links may expire.
  static const _kept = Duration(minutes: 10);

  /// Whether what was asked for is too old to open.
  bool get stale =>
      _asked != null && playerClock().difference(_askedAt!) >= _kept;

  /// Keeps the videos of an episode gone on to until the page asks for them.
  riv.ProviderSubscription<Future<VideoList>>? _playing;

  /// Whether the episode playing has had its next one asked for.
  bool askedForNext = false;

  bool get waiting => _asked != null;
  bool holds(Chapter episode) => _asked?.$1 == episode;

  riv.ProviderSubscription<Future<VideoList>> ask(Chapter episode) {
    if (stale) {
      drop();
      // What the provider still holds is as old.
      _ref.invalidate(getVideoListProvider(episode: episode));
    }
    if (_asked case final asked? when asked.$1.id == episode.id) {
      return asked.$2;
    }
    // Another was picked before the one asked for had its turn.
    _asked?.$2.close();
    final videos = _ref.listenManual(
      getVideoListProvider(episode: episode).future,
      (_, _) {},
    );
    _askedAt = playerClock();
    _handed = (episode, _askedAt!);
    // Asked again by its own page.
    videos.read().then((_) {}, onError: (_) => _forget(episode));
    _asked = (episode, videos);
    return videos;
  }

  /// The player goes on to the episode asked for.
  void take() {
    _playing?.close();
    _playing = _asked?.$2;
    _asked = null;
    askedForNext = false;
    _handed = null;
  }

  /// Lets go of what was asked for: it is to be asked anew.
  void drop() {
    close();
    _asked?.$2.close();
    _asked = null;
  }

  /// The page closes, and hands nothing on.
  void close() => _forget(_asked?.$1);

  static void _forget(Chapter? episode) {
    if (_handed?.$1 == episode) _handed = null;
  }
}
