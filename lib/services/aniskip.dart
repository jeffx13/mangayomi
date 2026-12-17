import 'dart:convert';

import 'package:http/http.dart' show Client;
import 'package:http_interceptor/http_interceptor.dart' show InterceptedClient;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// The times are an extra that playback never waits for, so a challenge here
/// must not look as if the video were blocked.
InterceptedClient aniSkipClient() => MClient.init(
  reqcopyWith: {'useDartHttpClient': true},
  showCloudFlareError: false,
);

/// The number AniSkip knows [episode] of [title] by in [show]. A special or
/// 12.5 has none, nor has one of another season that a source lists along.
int? episodeNumberIn(SkipShow show, String title, Chapter episode) {
  final (season, number) = ChapterRecognition().seasonAndNumberOf(
    title,
    episode,
  );
  if (season > 0 &&
      [title, show.title].every((name) => showKey(name).season != season)) {
    return null;
  }
  return number != null && number >= 1 && number == number.roundToDouble()
      ? number.toInt()
      : null;
}

/// The parts AniSkip has for an episode of the show [malId] on MyAnimeList.
/// [length] is the video's: cuts of other lengths have other times.
Future<List<SkipSpan>> fetchSkipTimes(
  int malId,
  int episode,
  Duration length, {
  Client? client,
}) async {
  final response = await (client ?? aniSkipClient()).get(
    Uri.https('api.aniskip.com', '/v2/skip-times/$malId/$episode', {
      'types': ['op', 'ed', 'mixed-op', 'mixed-ed', 'recap'],
      'episodeLength': '${length.inMilliseconds / 1000}',
    }),
  );
  return readSkipTimes(jsonDecode(response.body), length);
}
