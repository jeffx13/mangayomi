import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/show_search.dart';
import 'package:mangayomi/utils/log/logger.dart';

final _han = RegExp(r'\p{Script=Han}', unicode: true);
final _kana = RegExp(r'[\u3040-\u30FF]');

/// How long a source waits for a name before it is searched as it is.
const _nameWait = Duration(seconds: 10);

/// Chinese sources get Bangumi's Chinese name, English ones the English,
/// Japanese ones the original, all others [query].
class SourceQueries {
  SourceQueries(this.query, this.names, {required this.itemType});

  final String query;
  final TitleNames names;
  final ItemType itemType;

  // Each asked once, however many sources want it.
  late final Future<TitleNames> _known = _askAniList();
  late final Future<String?> _chinese = _askBangumi();

  Future<String> forLanguage(String lang) async =>
      switch (lang.toLowerCase().split(RegExp('[-_]')).first) {
        'zh' => await _chinese ?? query,
        'en' => (await _known).english ?? query,
        'ja' => (await _known).native ?? query,
        _ => query,
      };

  Future<TitleNames> _askAniList() async {
    if (names.later case final later?) {
      try {
        return await later.timeout(_nameWait);
      } catch (error) {
        AppLogger.log('[search] $error', logLevel: LogLevel.warning);
        return names;
      }
    }
    final id = names.anilistId;
    if (names.english != null || names.native != null || id == null) {
      return names;
    }
    try {
      final found = await fetchTitles(id).timeout(_nameWait);
      return TitleNames(english: found.english, native: found.native);
    } catch (error) {
      AppLogger.log('[search] $error', logLevel: LogLevel.warning);
      return names;
    }
  }

  Future<String?> _askBangumi() async {
    final native = (await _known).native;
    try {
      final chinese = await chineseName(
        native ?? query,
        book: itemType != ItemType.anime,
      ).timeout(_nameWait);
      if (chinese != null) return chinese;
    } catch (error) {
      AppLogger.log('[search] $error', logLevel: LogLevel.warning);
    }
    // Chinese already: a manhua Bangumi does not list.
    return native != null && _han.hasMatch(native) && !_kana.hasMatch(native)
        ? native
        : null;
  }
}
