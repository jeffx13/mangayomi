import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/xpath_selector.dart';
import 'package:mangayomi/utils/error_toast.dart';

class VidBomExtractor {
  final InterceptedClient client = MClient.init(
    reqcopyWith: {'useDartHttpClient': true},
  );

  Future<List<Video>> videosFromUrl(String url) async {
    try {
      final response = await client.get(Uri.parse(url));
      final script = xpathSelector(response.body)
          .queryXPath('//script[contains(text(), "sources")]/text()')
          .attrs;

      if (script.isEmpty) return [];
      final data = script.first!
          .substringAfter('sources: [')
          .substringBefore('],');

      return data.split('file:"').skip(1).map((source) {
        final src = source.substringBefore('"');
        final label = source.contains('label:"')
            ? source.substringAfter('label:"').substringBefore('"')
            : '';
        return Video(src, label.isEmpty ? 'Vidbom' : 'Vidbom - $label', src);
      }).toList();
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'vidbom_extractor');
      return [];
    }
  }
}
