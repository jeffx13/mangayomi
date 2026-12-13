import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/response_url.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/error_toast.dart';

class DoodExtractor {
  Future<List<Video>> videosFromUrl(
    String url, {
    String? quality,
    bool redirect = true,
  }) async {
    final InterceptedClient client = MClient.init(
      reqcopyWith: {'useDartHttpClient': true},
    );
    final newQuality =
        quality ?? (redirect ? 'Doodstream mirror' : 'Doodstream');

    try {
      final (response, finalUrl) = await sendFollowing(
        client,
        http.Request('GET', Uri.parse(url)),
      );
      final newUrl = redirect ? finalUrl.toString() : url;

      final doodHost = RegExp('https://(.*?)/').firstMatch(newUrl)!.group(1)!;
      final content = response.body;
      if (!content.contains("'/pass_md5/")) return [];
      final md5 = content.substringAfter("'/pass_md5/").substringBefore("',");
      final token = md5.substring(md5.lastIndexOf('/') + 1);
      final randomString = getRandomString();
      final expiry = DateTime.now().millisecondsSinceEpoch;
      final videoUrlStart = await client.get(
        Uri.parse('https://$doodHost/pass_md5/$md5'),
        headers: {'referer': newUrl},
      );
      final base = videoUrlStart.body;
      if (videoUrlStart.statusCode != 200 || !base.startsWith('http')) {
        return [];
      }

      final videoUrl = '$base$randomString?token=$token&expiry=$expiry';
      return [
        Video(
          newUrl,
          newQuality,
          videoUrl,
          headers: {'User-Agent': 'Mangayomi', 'Referer': 'https://$doodHost/'},
        ),
      ];
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'dood_extractor');
      return [];
    }
  }

  String getRandomString({int length = 10}) {
    const allowedChars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(
      length,
      (index) =>
          allowedChars.runes.elementAt(Random().nextInt(allowedChars.length)),
    ).join();
  }
}
