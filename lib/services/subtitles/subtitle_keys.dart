import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/services/secure_storage.dart';
import 'package:mangayomi/services/subtitles/assrt_source.dart';
import 'package:mangayomi/services/subtitles/jimaku_source.dart';
import 'package:mangayomi/services/subtitles/subdl_source.dart';
import 'package:mangayomi/services/subtitles/subtitle_source.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The keys a person has for subtitle services: in this device's secure
/// storage only, and in a backup only as other keys are.
abstract final class SubtitleKeys {
  static const prefix = 'subtitle_key_';

  static String nameOf(SubtitleSourceId source) => '$prefix${source.name}';

  static final sources = [
    for (final source in SubtitleSourceId.values)
      if (source.key != null) source,
  ];

  /// Empty where there is none.
  static Future<String> read(SubtitleSourceId source) async {
    try {
      return await deviceOnlySecureStorage.read(key: nameOf(source)) ?? '';
    } catch (_) {
      AppLogger.log('[subtitles] the keychain could not be read');
      return '';
    }
  }

  /// Keeps [value], or forgets the key for an empty one; false when the
  /// keychain refused it.
  static Future<bool> write(SubtitleSourceId source, String value) async {
    try {
      await deviceOnlySecureStorage.delete(key: nameOf(source));
      if (value.trim().isNotEmpty) {
        await deviceOnlySecureStorage.write(
          key: nameOf(source),
          value: value.trim(),
        );
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Null when [source] takes [key], else why not.
  static Future<ServiceFailure?> check(
    SubtitleSourceId source,
    String key, {
    ServiceNet? net,
  }) async {
    final used = net ?? ServiceNet();
    final asked = switch (source) {
      SubtitleSourceId.subdl => SubdlSource(used, key),
      SubtitleSourceId.assrt => AssrtSource(used, key),
      _ => JimakuSource(used, key),
    };
    try {
      await asked.find(
        SubtitleAsk(
          episode: const EpisodeQuery(names: ['Frieren'], episode: 1),
          languages: const ['en', 'ja'],
          ids: Future.value((imdb: null, names: ['Frieren'], chinese: null)),
        ),
      );
      return null;
    } catch (error) {
      return ServiceFailure.of(error);
    }
  }
}
