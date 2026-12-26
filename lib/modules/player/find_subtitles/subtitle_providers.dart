import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';

/// What the subtitle search asks through; tests give one that answers itself.
final subtitleNetProvider = Provider<ServiceNet>((ref) => ServiceNet());

/// Builds the engine of the subtitle search.
final subtitleSearchProvider =
    Provider<
      SubtitleSearch Function(
        EpisodeQuery episode, {
        EpisodeQuery? playing,
        Duration? length,
        String? imdb,
        SubtitleOptions? options,
      })
    >(
      (ref) =>
          (episode, {playing, length, imdb, options}) => SubtitleSearch(
            episode: episode,
            playing: playing,
            length: length,
            imdb: imdb,
            options: options,
            net: ref.watch(subtitleNetProvider),
          ),
    );
