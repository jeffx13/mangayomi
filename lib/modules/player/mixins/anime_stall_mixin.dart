import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
import 'package:mangayomi/modules/player/utils/stall_watch.dart';
import 'package:mangayomi/services/torrent_server.dart';

/// What to say of a video that stands still.
sealed class Stall {
  const Stall();
}

/// A way out: [other] names the video of another server to try, null where
/// only loading the same one again is left.
final class StallOffer extends Stall {
  const StallOffer({
    required this.other,
    required this.go,
    required this.keepWaiting,
  });

  final String? other;
  final VoidCallback go;
  final VoidCallback keepWaiting;
}

/// What a torrent that is still downloading waits for, where it says.
final class StallTorrent extends Stall {
  const StallTorrent({this.peers, this.done});

  final int? peers;
  final double? done;
}

/// Watches for a video that stands still while it loads, and offers what the
/// player offers when a server fails, or takes it where that is switched on.
mixin AnimeStallMixin<T extends riv.ConsumerStatefulWidget>
    on AnimeTrackSelectionMixin<T>, AnimePlaybackFailureMixin<T> {
  /// Nothing should move, or no one would see an offer: off screen, being
  /// sought, or a file on this device.
  bool get stallExpected;

  /// Null while the video moves, and while there is nothing to say.
  final stall = ValueNotifier<Stall?>(null);
  final _watch = StallWatch();
  Timer? _stallTimer;

  /// Said in place of a way out, which with no connection leads nowhere.
  final offline = ValueNotifier(false);
  StreamSubscription<List<ConnectivityResult>>? _connections;
  bool _asking = false;
  int _sinceTorrentAsked = 0;

  void startStallWatch() {
    _stallTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _checkStall(),
    );
    _connections = Connectivity().onConnectivityChanged.listen((now) {
      if (!now.contains(ConnectivityResult.none)) _onOnline();
    }, onError: (_) {});
    playbackFailure.addListener(_onFailure);
  }

  void stopStallWatch() {
    _stallTimer?.cancel();
    _connections?.cancel();
    playbackFailure.removeListener(_onFailure);
    stall.dispose();
    offline.dispose();
  }

  /// Whether what failed was asked for over the net.
  bool get failedOnline => !isLocalForTracks;

  void _onFailure() {
    if (playbackFailure.value != null && failedOnline) {
      unawaited(_checkFailedOffline());
    }
  }

  Future<void> _checkFailedOffline() async {
    final lost = await hasNoConnection();
    if (lost && mounted && playbackFailure.value != null) offline.value = true;
  }

  /// The connection is back: the same video again, once.
  void _onOnline() {
    if (!offline.value) return;
    offline.value = false;
    reopen();
  }

  @override
  void notePlayed(Duration position) {
    super.notePlayed(position);
    offline.value = false;
  }

  /// For another episode, played by the same page.
  void resetStall() {
    _watch.reset();
    leftServers.clear();
    stall.value = null;
    offline.value = false;
  }

  void _checkStall() {
    if (!mounted) return;
    final state = trackPlayer.state;
    _watch.tick(
      counts:
          state.playing &&
          !state.completed &&
          playbackFailure.value == null &&
          !stallExpected,
      position: state.position,
    );
    if (!_watch.stalled) {
      stall.value = null;
    } else if (stallIsTorrent) {
      unawaited(_checkTorrent());
    } else if (stall.value == null && _watch.due) {
      unawaited(_offerIfOnline());
    }
  }

  Future<void> _offerIfOnline() async {
    if (_asking) return;
    _asking = true;
    final lost = await hasNoConnection();
    _asking = false;
    if (!mounted) return;
    if (lost) {
      offline.value = true;
    } else if (offline.value) {
      _onOnline();
    } else {
      _offer();
    }
  }

  void _offer() {
    if (!_watch.due) return;
    _watch.offered();
    final current = selectedVideoPrefs.value?.videoTrack?.title;
    // A torrent's other videos are other files, not other servers.
    final other = stallIsTorrent
        ? null
        : otherServer(
            trackVideos,
            current,
            stalled: leftServers,
            failed: failedVideoUrls,
          );
    if (!stallIsTorrent && goOnByItself(current)) {
      stall.value = null;
      // The next one is owed the same patience.
      _watch.reset();
      return;
    }
    stall.value = StallOffer(
      other: other?.quality,
      go: () {
        stall.value = null;
        if (other == null) {
          unawaited(loadAgain());
          return;
        }
        if (current != null) leftServers.add(serverOf(current));
        playServer(other);
      },
      keepWaiting: () => stall.value = null,
    );
  }

  /// Asked again every few seconds, as the peers come and go.
  Future<void> _checkTorrent() async {
    if (_asking || (stall.value != null && ++_sinceTorrentAsked < 5)) return;
    _asking = true;
    _sinceTorrentAsked = 0;
    final url = selectedVideoPrefs.value?.videoTrack?.id;
    final progress = url == null ? null : await torrentProgress(Uri.parse(url));
    _asking = false;
    if (!mounted || !_watch.stalled) return;
    // All of it is here: the torrent is not what it waits for.
    if ((progress?.done ?? 0) >= 1) return _offer();
    stall.value = StallTorrent(peers: progress?.peers, done: progress?.done);
  }

  @protected
  Future<({int peers, double done})?> torrentProgress(Uri stream) =>
      MTorrentServer().progress(stream);
}
