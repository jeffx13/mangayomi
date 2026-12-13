import 'dart:convert';

import 'package:http_interceptor/http_interceptor.dart';
import 'package:js_packer/js_packer.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/anime_extractors/hls_master_playlist.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/xpath_selector.dart';
import 'package:mangayomi/utils/error_toast.dart';

class FilemoonExtractor {
  final InterceptedClient client = MClient.init(
    reqcopyWith: {'useDartHttpClient': true},
  );

  Future<List<Video>> videosFromUrl(
    String url,
    String prefix,
    String suffix,
  ) async {
    prefix = prefix.isEmpty ? "Filemoon " : prefix;
    try {
      final videoHeaders = {
        'Referer': url,
        'Origin': 'https://${Uri.parse(url).host}',
      };
      final response = await client.get(Uri.parse(url));

      final jsEval = xpathSelector(response.body)
          .queryXPath('//script[contains(text(), "eval")]/text()')
          .attr;

      final unpacked = JSPacker(jsEval!).unpack() ?? "";

      final masterUrl = unpacked.isNotEmpty
          ? unpacked.substringAfter('{file:"').substringBefore('"}')
          : '';

      if (masterUrl.isEmpty) {
        return [];
      }
      List<Track> subtitleTracks = [];
      final subUrl =
          Uri.parse(url).queryParameters["sub.info"] ??
          RegExp(r"fetch\('(https?://[^']+)'").firstMatch(unpacked)?.group(1);
      if (subUrl != null && Uri.tryParse(subUrl)?.hasScheme == true) {
        try {
          final subResponse = await client.get(
            Uri.parse(subUrl),
            headers: videoHeaders,
          );
          final subList = jsonDecode(subResponse.body) as List;
          for (var item in subList) {
            subtitleTracks.add(Track(file: item["file"], label: item["label"]));
          }
        } catch (error, stackTrace) {
          recordError(error, stack: stackTrace, source: 'filemoon');
        }
      }

      final masterPlaylistResponse = await client.get(Uri.parse(masterUrl));
      final masterPlaylist = masterPlaylistResponse.body;

      return parseMasterPlaylist(masterPlaylist, Uri.parse(masterUrl))
          .map(
            (v) => Video(
              v.url,
              "$prefix - ${v.quality} $suffix".trim(),
              v.url,
              headers: videoHeaders,
              subtitles: subtitleTracks,
            ),
          )
          .toList();
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'filemoon');
      return [];
    }
  }
}
