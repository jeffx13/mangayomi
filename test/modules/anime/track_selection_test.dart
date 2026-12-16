import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/anime/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/utils/video_prefs.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:media_kit/media_kit.dart' hide Track;

void main() {
  Future<_HostState> pump(WidgetTester tester) async {
    var asked = 0;
    final host = GlobalKey<_HostState>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Signed links: another one each time they are asked for.
          getVideoListProvider.overrideWith((ref, _) async {
            asked++;
            return (
              [
                Video('1080-$asked', '1080p', ''),
                Video('720-$asked', '720p', ''),
              ],
              false,
              <String>[],
              null,
            );
          }),
        ],
        child: _Host(key: host),
      ),
    );
    return host.currentState!;
  }

  testWidgets('Retry plays the same quality again from a fresh link', (
    tester,
  ) async {
    final host = await pump(tester);
    host.reportPlaybackFailure('loading failed');
    final failure = host.playbackFailure.value!;
    expect(failure.reason, 'loading failed (720p)');
    expect(failure.other, '1080p');

    failure.retry();
    expect(host.playbackFailure.value, isNull, reason: 'gone as it tries');
    await tester.pump();
    expect(host.opened, ['720-1']);
  });

  testWidgets('a failed video offers one not tried yet', (tester) async {
    final host = await pump(tester);
    host.reportPlaybackFailure('loading failed');
    host.playbackFailure.value!.playOther!();
    expect(host.opened, ['1080-0']);
    host.reportPlaybackFailure('loading failed');
    expect(host.playbackFailure.value!.other, isNull, reason: 'both failed');
  });

  testWidgets('another quality goes on as the one before: playing or paused', (
    tester,
  ) async {
    final host = await pump(tester);
    final other = VideoPrefs(
      videoTrack: const VideoTrack('1080-0', '1080p', '1080p'),
    );
    host.switchVideo(other);
    expect((host.opened.last, host.played), ('1080-0', false));
    host.player.state = const PlayerState(playing: true);
    host.switchVideo(other);
    expect(host.played, isTrue);
    // One that failed stands still, but the viewer wants to see it.
    host.player.state = const PlayerState();
    host.reportPlaybackFailure('loading failed');
    host.switchVideo(other);
    expect(host.played, isTrue);
  });

  testWidgets("a stream's own subtitles are chosen once it says which", (
    tester,
  ) async {
    final host = await pump(tester);
    // The first position comes before the file has opened.
    host.initializeDefaultSubtitleAndAudioTracks();
    await tester.pump();
    expect(host.player.subtitles, isEmpty);

    host.player.say(
      const Tracks(
        audio: [
          AudioTrack('auto', null, null),
          AudioTrack('no', null, null),
          AudioTrack('1', null, 'jpn'),
        ],
        subtitle: [
          SubtitleTrack('auto', null, null),
          SubtitleTrack('no', null, null),
          SubtitleTrack('2', 'Español', 'spa'),
          SubtitleTrack('3', 'English CC', null),
        ],
      ),
    );
    await tester.pump();
    expect(host.player.subtitles, ['3']);
  });
}

class _Host extends ConsumerStatefulWidget {
  const _Host({super.key});

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host>
    with AnimeTrackSelectionMixin<_Host> {
  final player = _Player();
  final opened = <String>[];
  bool? played;

  @override
  Player get trackPlayer => player;
  @override
  final trackEpisode = Chapter(mangaId: 1, name: 'Episode 1');
  @override
  final trackVideos = [
    Video('1080-0', '1080p', ''),
    Video('720-0', '720p', ''),
  ];
  @override
  Video get firstVideoForTracks => trackVideos.first;
  @override
  bool get isLocalForTracks => false;
  @override
  String get defaultSubtitleLanguage => 'English';
  @override
  bool get subtitlesOnByDefault => true;
  @override
  String get preferredAudioLanguagesCsv => '';
  @override
  final selectedVideoPrefs = ValueNotifier(
    VideoPrefs(videoTrack: const VideoTrack('720-0', '720p', '720p')),
  );
  @override
  final seriesPicks = SeriesPicks();

  @override
  Future<void> openMediaFromTrackSelection(
    VideoPrefs prefs, {
    bool play = true,
  }) async {
    played = play;
    clearPlaybackFailure(opening: prefs.videoTrack!.id);
    opened.add(prefs.videoTrack!.id);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A player that has opened nothing until it [say]s which tracks it has.
class _Player extends Fake implements Player {
  final _tracks = StreamController<Tracks>.broadcast();
  final subtitles = <String>[];

  void say(Tracks tracks) {
    state = state.copyWith(tracks: tracks);
    _tracks.add(tracks);
  }

  @override
  PlayerState state = const PlayerState();
  @override
  late final PlayerStream stream = _Stream(_tracks.stream);
  @override
  PlatformPlayer? get platform => null;
  @override
  Future<void> stop() async {}
  @override
  Future<void> setSubtitleTrack(SubtitleTrack track) async =>
      subtitles.add(track.id);
}

class _Stream extends Fake implements PlayerStream {
  _Stream(this.tracks);

  @override
  final Stream<Tracks> tracks;
}
