import 'package:html/parser.dart' show parse;
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/anime_extractors/hls_master_playlist.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/extensions/dom_extensions.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

class OkruExtractor {
  final InterceptedClient client = MClient.init(
    reqcopyWith: {'useDartHttpClient': true},
  );

  Future<List<Video>> videosFromUrl(
    String url, {
    String prefix = "",
    bool fixQualities = true,
  }) async {
    try {
      final response = await client.get(Uri.parse(url));
      final document = parse(response.body);
      final videoString = document
          .selectFirst('div[data-options]')
          ?.attr("data-options");

      if (videoString == null) {
        return [];
      }

      if (videoString.contains('ondemandHls')) {
        final playlistUrl = Uri.parse(
          videoString
              .substringAfter("ondemandHls\\\":\\\"")
              .substringBefore("\\\"")
              .replaceAll("\\\\u0026", "&"),
        );

        final masterPlaylistResponse = await client.get(playlistUrl);
        final masterPlaylist = masterPlaylistResponse.body;

        return parseMasterPlaylist(masterPlaylist, playlistUrl)
            .map((v) => Video(v.url, "${prefix}Okru:${v.quality}", v.url))
            .toList();
      }
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'okru_extractor');
    }
    return [];
  }
}
