import 'package:http_interceptor/http_interceptor.dart';
import 'package:js_packer/js_packer.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/anime_extractors/hls_master_playlist.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/xpath_selector.dart';
import 'package:mangayomi/utils/error_toast.dart';

class StreamWishExtractor {
  final InterceptedClient client = MClient.init(
    reqcopyWith: {'useDartHttpClient': true},
  );
  final Map<String, String> headers = {};

  Future<List<Video>> videosFromUrl(String url, String prefix) async {
    final videoList = <Video>[];
    try {
      final response = await client.get(Uri.parse(url), headers: headers);

      final jsEval = xpathSelector(response.body)
          .queryXPath('//script[contains(text(), "m3u8")]/text()')
          .attrs;
      if (jsEval.isEmpty) {
        return [];
      }

      String? masterUrl = jsEval.first!
          .let((script) {
            if (script.contains("function(p,a,c")) {
              return JSPacker(script).unpack() ?? "";
            }
            return script;
          })
          .substringAfter('source')
          .substringAfter('file:"')
          .substringBefore('"');

      if (masterUrl.isEmpty) return [];

      final playlistHeaders = Map<String, String>.from(headers)
        ..addAll({
          'Accept': '*/*',
          'Host': Uri.parse(masterUrl).host,
          'Origin': 'https://${Uri.parse(url).host}',
          'Referer': 'https://${Uri.parse(url).host}/',
        });

      final masterPlaylistResponse = await client.get(
        Uri.parse(masterUrl),
        headers: playlistHeaders,
      );
      final masterPlaylist = masterPlaylistResponse.body;

      for (final variant in parseMasterPlaylist(
        masterPlaylist,
        Uri.parse(masterUrl),
      )) {
        videoList.add(
          Video(
            variant.url,
            '$prefix - ${variant.quality}',
            variant.url,
            headers: playlistHeaders,
          ),
        );
      }

      return videoList;
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'streamwish_extractor');
      return [];
    }
  }
}
