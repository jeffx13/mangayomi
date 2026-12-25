import 'dart:async';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/player/anime_episode_view.dart';
import 'package:mangayomi/modules/player/player_session.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/once_built.dart';
import 'package:mangayomi/utils/plays_on.dart';
import 'package:material_ui/material_ui.dart';

/// The page of the player. A book that plays as it closes goes on in
/// [KeptPlayer], and comes back once a page is opened for it.
class AnimePlayerView extends StatefulWidget {
  final int episodeId;
  const AnimePlayerView({super.key, required this.episodeId});

  @override
  State<AnimePlayerView> createState() => _AnimePlayerViewState();
}

class _AnimePlayerViewState extends State<AnimePlayerView> {
  static final _open = <Object>{};

  late final PlayerSession _session;
  ModalRoute<Object?>? _route;
  bool _closed = false;

  /// The same widget at every build: what is built below asks for much.
  late final _player = AnimeEpisodeView(key: _session.view, session: _session);

  @override
  void initState() {
    super.initState();
    final wanted = chapterRepository.getById(widget.episodeId);
    final kept = PlayerSession.kept;
    final takesOver = kept != null && kept.holds(wanted);
    _session = takesOver ? kept : PlayerSession(wanted, host: this);
    _session.host.addListener(_hosted);
    // Nothing else may be built anew while this is.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!takesOver) kept?.end();
      if (_closed || !mounted) return;
      _open.add(this);
      playerOpen.value = true;
      if (takesOver) _session.showOn(this, wanted);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route == _route) return;
    _follow(on: false);
    _route = route;
    _follow(on: true);
  }

  void _follow({required bool on}) {
    for (final motion in [_route?.animation, _route?.secondaryAnimation]) {
      on
          ? motion?.addStatusListener(_onMoved)
          : motion?.removeStatusListener(_onMoved);
    }
  }

  void _hosted() => setState(() {});

  void _onClosed() {
    _closed = true;
    _open.remove(this);
    final playsOn = _session.leave();
    onceBuilt(() {
      if (!playsOn) _session.forget();
      playerOpen.value = _open.isNotEmpty;
      _handOver();
    });
  }

  void _onMoved(AnimationStatus _) => _handOver();

  /// Once the page is out of sight: until then it slides away as it is.
  void _handOver() {
    if (!_session.isKept || _session.host.value != this) return;
    if ((_route?.animation?.isDismissed ?? true) ||
        (_route?.secondaryAnimation?.isCompleted ?? false)) {
      PlayerSession.home?.take(_session);
    }
  }

  @override
  void dispose() {
    _follow(on: false);
    _session.host.removeListener(_hosted);
    _open.remove(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      playerOpen.value = _open.isNotEmpty;
      // Taken down before it could be handed over.
      if (_session.host.value == this) _session.end();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (closed, _) {
      if (closed) _onClosed();
    },
    child: _session.host.value == this
        ? _player
        : ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
  );
}

/// Where the player of a book lives while it has no page. It draws nothing.
class KeptPlayer extends StatefulWidget {
  const KeptPlayer({super.key});

  /// Plays [episode] on without a page for it.
  static void play(Chapter episode) => PlayerSession(episode).start();

  @override
  State<KeptPlayer> createState() => _KeptPlayerState();
}

class _KeptPlayerState extends State<KeptPlayer> implements PlayerHome {
  PlayerSession? _session;
  StreamSubscription<Manga?>? _title;

  @override
  void initState() {
    super.initState();
    PlayerSession.home = this;
  }

  @override
  void take(PlayerSession session) {
    _let();
    _session = session..host.addListener(_hosted);
    session.host.value = this;
    // Deleted while it plays on.
    _title = mangaRepository.watchById(session.episode.mangaId!).listen((
      title,
    ) {
      if (title == null) session.end(save: false);
    });
  }

  void _let() {
    unawaited(_title?.cancel());
    _session?.host.removeListener(_hosted);
    _session = null;
  }

  void _hosted() => setState(() {
    if (_session?.host.value != this) _let();
  });

  @override
  void dispose() {
    _let();
    if (PlayerSession.home == this) PlayerSession.home = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return session == null
        ? const SizedBox.shrink()
        : AnimeEpisodeView(key: session.view, session: session, kept: true);
  }
}
