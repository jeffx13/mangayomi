import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/once_built.dart';
import 'package:mangayomi/utils/plays_on.dart';

/// What a [PlayerSession] asks of its player, once there is a file to play.
abstract interface class SessionPlayer {
  Chapter get episode;
  String? get part;
  double? get progress;
  bool get playing;
  bool get loading;
  String? get notice;
  void toggle();
  void skipBack();

  /// Its page closes: whether the book plays on, and has given the screen back.
  bool leavePage();

  /// Its page closed and it does not play on: no bar for it at the next start.
  void forget();

  /// Its page is open again, to show [wanted].
  void showAgain(Chapter wanted);

  /// Pauses for good, its place written down where it is to be [save]d.
  void finish({required bool save});
}

/// Where a player lives that has no page.
abstract interface class PlayerHome {
  void take(PlayerSession session);
}

/// One player, wherever it is built: on its page, or out of sight while a book
/// plays on with the page closed.
class PlayerSession extends ChangeNotifier implements PlaysOn {
  PlayerSession(this.opened, {Object? host}) : host = ValueNotifier(host);

  /// The app's; without one a player ends with its page.
  static PlayerHome? home;

  /// The one that plays on, which [playsOn] is told of outside of a build.
  static PlayerSession? _kept;
  static PlayerSession? get kept => _kept;
  bool get isKept => _kept == this;

  /// The file it was opened with.
  final Chapter opened;

  /// Carries the player, whole, from one host to another.
  final view = GlobalKey();

  /// Who builds it.
  final ValueNotifier<Object?> host;

  SessionPlayer? _player;

  /// Why no file came for a player started without a page, and how to ask again.
  (String, VoidCallback)? _failed;

  void attach(SessionPlayer player) {
    _player = player;
    _failed = null;
  }

  void detach(SessionPlayer player) {
    if (_player == player) _player = null;
  }

  void failed(String said, {required VoidCallback retry}) {
    _failed = (said, retry);
    changed();
  }

  /// Something the bar shows is another.
  void changed() {
    if (isKept) notifyListeners();
  }

  /// Its page closes. Whether the book plays on without it.
  bool leave() {
    if (isKept) return true;
    if (home == null || !(_player?.leavePage() ?? false)) return false;
    _keep(this);
    return true;
  }

  void forget() => _player?.forget();

  /// Plays without ever having had a page.
  void start() {
    _keep(this);
    home?.take(this);
    // Until its player does, and hears of another sound itself.
    NowPlaying.claim(this, (command, _) {
      if (command == NowPlayingCommand.replaced && _player == null) end();
    }, video: true);
  }

  /// Whether a page that is to open [wanted] takes this player over: another
  /// file of its book goes on in it, its speed and sleep timer with it.
  bool holds(Chapter wanted) =>
      wanted.id == episode.id ||
      _player != null && wanted.mangaId == episode.mangaId;

  void showOn(Object page, Chapter wanted) {
    _keep(null);
    host.value = page;
    SchedulerBinding.instance.addPostFrameCallback(
      (_) => _player?.showAgain(wanted),
    );
  }

  static void _keep(PlayerSession? session) {
    _kept = session;
    // The router may close a page while it builds.
    onceBuilt(() => playsOn.value = _kept);
  }

  @override
  Chapter get episode => _player?.episode ?? opened;
  @override
  String? get part => _player?.part;
  @override
  double? get progress => _player?.progress;
  @override
  bool get playing => _player?.playing ?? _failed == null;
  @override
  bool get loading => _player?.loading ?? _failed == null;
  @override
  String? get notice => _player?.notice ?? _failed?.$1;

  @override
  void toggle() {
    if (_player case final player?) return player.toggle();
    final failed = _failed;
    // Paused before the file came: the bar is as it was before Play.
    if (failed == null) return end();
    _failed = null;
    failed.$2();
    changed();
  }

  @override
  void skipBack() => _player?.skipBack();

  @override
  void end({bool save = true}) {
    if (!isKept) return;
    _player?.finish(save: save);
    NowPlaying.release(this);
    _keep(null);
    // On a page still sliding away it goes with that.
    if (host.value == home) host.value = null;
  }
}
