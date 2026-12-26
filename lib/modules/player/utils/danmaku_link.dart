import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/danmaku.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/providers/danmaku_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/danmaku/danmaku_search.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:media_kit/media_kit.dart';

/// Keeps the search for [episode]'s comments in step with the player: its
/// connections are opened at once, it searches when the source has none or the
/// series was given something else, and it is told where the video plays and
/// how long it is.
class DanmakuLink {
  DanmakuLink(WidgetRef ref, Chapter episode, Player player, SeriesPicks picks)
    : _ref = ref {
    final kept = ref.listenManual(danmakuSearchProvider(episode), (_, _) {});
    _search = kept.read();
    _subscriptions = [kept];
    bool enabled() => ref.read(danmakuOptionsStateProvider).enabled;
    var hasNone = false, chosen = false;
    void look() {
      if ((hasNone || chosen) && enabled()) unawaited(_search.start());
    }

    _subscriptions.add(
      ref.listenManual<AsyncValue<List<Danmaku>>>(
        getDanmakuProvider(episode: episode),
        (_, own) {
          hasNone = !own.isLoading && (own.value?.isEmpty ?? true);
          look();
        },
        fireImmediately: true,
      ),
    );
    _subscriptions.add(
      ref.listenManual<bool>(
        danmakuOptionsStateProvider.select((o) => o.enabled),
        (_, on) {
          if (on) look();
        },
      ),
    );
    unawaited(_search.warmUp(connect: enabled()));
    unawaited(
      _search.chosen().then((it) {
        chosen = it;
        if (ref.context.mounted) look();
      }),
    );

    void at(Duration position) => _search.playingAt(
      position -
          Duration(milliseconds: (picks.commentDelaySecs * 1000).round()),
    );
    void long(Duration length) {
      if (length > Duration.zero) _search.videoLength = length;
    }

    at(player.state.position);
    long(player.state.duration);
    _streams = [
      player.stream.position.listen(at),
      player.stream.duration.listen(long),
    ];
  }

  final WidgetRef _ref;
  late final DanmakuSearch _search;
  late final List<ProviderSubscription> _subscriptions;
  late final List<StreamSubscription> _streams;

  void dispose() {
    for (final stream in _streams) {
      unawaited(stream.cancel());
    }
    // The page's ref closes its own once it is gone.
    if (_ref.context.mounted) {
      for (final subscription in _subscriptions) {
        subscription.close();
      }
    }
  }
}
