import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' show Client;
import 'package:http_interceptor/http_interceptor.dart' show InterceptedClient;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:path_provider/path_provider.dart';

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
  if (ChapterRecognition.namesSpecial(title, episode.name ?? '')) return null;
  return number != null && number >= 1 && number == number.roundToDouble()
      ? number.toInt()
      : null;
}

/// Where AniSkip's answers are kept on this device.
Future<Directory> skipTimesDirectory() async =>
    Directory('${(await getApplicationSupportDirectory()).path}/skip_times');

/// Other cuts have other times; a zero [length] asks for every length. What
/// [keptIn] holds for this length is not asked again.
Future<List<SkipSpan>> fetchSkipTimes(
  int malId,
  int episode,
  Duration length, {
  Client? client,
  Directory? keptIn,
}) async {
  final kept = keptIn == null
      ? null
      : File('${keptIn.path}/$malId-$episode.json');
  if (kept != null && length > Duration.zero) {
    final results = await _keptFor(kept, length);
    if (results.isNotEmpty) {
      return readSkipTimes({'results': results}, length);
    }
  }
  final response = await (client ?? aniSkipClient()).get(
    Uri.https('api.aniskip.com', '/v2/skip-times/$malId/$episode', {
      'types': ['op', 'ed', 'mixed-op', 'mixed-ed', 'recap'],
      'episodeLength': '${length.inMilliseconds / 1000}',
    }),
  );
  final answer = jsonDecode(response.body);
  final spans = readSkipTimes(answer, length);
  // Not an episode unknown so far: someone may add it any day.
  if (kept != null) {
    if (answer case {'results': final List results} when results.isNotEmpty) {
      try {
        await kept.parent.create(recursive: true);
        await kept.writeAsString(
          jsonEncode({'length': length.inSeconds, 'results': results}),
        );
      } on FileSystemException {
        // A full disk keeps nothing, and the times are still good.
      }
    }
  }
  return spans;
}

/// The results in [kept] for a video of [length], give or take ten seconds.
Future<List<Object?>> _keptFor(File kept, Duration length) async {
  try {
    final {'length': num asked, 'results': List results} =
        jsonDecode(await kept.readAsString()) as Map;
    return [
      for (final result in results)
        if (result case Map result
            when (((result['episodeLength'] as num?) ?? asked) -
                        length.inSeconds)
                    .abs() <=
                10)
          result,
    ];
  } catch (_) {
    // None yet, or cut short: asked again.
    return const [];
  }
}
