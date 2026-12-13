import 'package:http/http.dart' as http;
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/anime_extractors/hls_master_playlist.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/response_url.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/error_toast.dart';

class StreamlareExtractor {
  final InterceptedClient client = MClient.init(
    reqcopyWith: {'useDartHttpClient': true},
  );

  Future<List<Video>> videosFromUrl(
    String url, {
    String prefix = "",
    String suffix = "",
  }) async {
    try {
      final id = url.split('/').last;
      final playlistResponse = await client.post(
        Uri.parse('https://slwatch.co/api/video/stream/get'),
        headers: {'Content-Type': 'application/json'},
        body: '{"id":"$id"}',
      );

      final playlist = playlistResponse.body;
      final type = playlist.substringAfter('"type":"').substringBefore('"');

      if (type == 'hls') {
        final masterPlaylistUrl = playlist
            .substringAfter('"file":"')
            .substringBefore('"')
            .replaceAll(r'\/', '/');
        final masterPlaylistResponse = await client.get(
          Uri.parse(masterPlaylistUrl),
        );
        final masterPlaylist = masterPlaylistResponse.body;

        return parseMasterPlaylist(masterPlaylist, Uri.parse(masterPlaylistUrl))
            .map(
              (v) =>
                  Video(v.url, _buildQuality(v.quality, prefix, suffix), v.url),
            )
            .toList();
      } else {
        const separator = '"label":"';
        List<Video> videoList = [];
        List<String> values = playlist
            .substringAfter(separator)
            .split(separator);
        for (var value in values) {
          final quality = value.substringAfter(separator).substringBefore('",');
          final apiUrl = value
              .substringAfter('"file":"')
              .substringBefore('",')
              .replaceAll('\\', '');
          final (_, finalUrl) = await sendFollowing(
            client,
            http.Request('POST', Uri.parse(apiUrl)),
          );
          final videoUrl = finalUrl.toString();

          videoList.add(
            Video(videoUrl, _buildQuality(quality, prefix, suffix), videoUrl),
          );
        }
        return videoList;
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'streamlare_extractor');
      return [];
    }
  }

  String _buildQuality(
    String resolution, [
    String prefix = '',
    String suffix = '',
  ]) {
    final buffer = StringBuffer();
    if (prefix.isNotEmpty) buffer.write('$prefix ');
    buffer.write('Streamlare:$resolution');
    if (suffix.isNotEmpty) buffer.write(' $suffix');

    return buffer.toString();
  }
}
