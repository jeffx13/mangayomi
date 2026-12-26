import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:mangayomi/services/danmaku/danmaku_names.dart';
import 'package:mangayomi/services/http/service_net.dart';
import 'package:mangayomi/utils/chinese.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// What bangumi-data says of one anime, [others] being its further Chinese
/// names: 航海王 of 海贼王.
typedef AnimeNames = ({String chinese, List<String> others, String? bilibili});

/// The Chinese names of anime by their ids and other names, from bangumi-data
/// (CC BY 4.0), which is kept on the device for a week.
class BangumiData {
  BangumiData(this.net, {Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationCacheDirectory;

  final ServiceNet net;
  final Future<Directory> Function() _directory;
  Future<List>? _items;

  Future<AnimeNames?> find({
    required List<String> names,
    required int season,
    int? malId,
    int? aniListId,
  }) async {
    final List items;
    try {
      items = await (_items ??= _load());
    } catch (_) {
      _items = null;
      rethrow;
    }
    bool has(Map item, String site, int? id) =>
        id != null && (item['ids'] as Map)[site] == '$id';
    Map? found;
    for (final item in items.cast<Map>()) {
      if (has(item, 'mal', malId) || has(item, 'anilist', aniListId)) {
        found = item;
        break;
      }
    }
    if (found == null) {
      final wanted = DanmakuWanted(names, season);
      for (final item in items.cast<Map>()) {
        if ((item['names'] as List).any(
          (name) =>
              wanted.startsLike('$name') &&
              wanted.judge('$name') == (true, null),
        )) {
          found = item;
          break;
        }
      }
    }
    if (found == null) return null;
    final chinese = found['zh'] as String;
    return (
      chinese: chinese,
      others: {
        for (final name in found['names'] as List)
          if (isChineseName('$name')) simplified('$name'),
      }.difference({simplified(chinese)}).toList(),
      bilibili: (found['ids'] as Map)['bilibili'] as String?,
    );
  }

  /// One read of each file at a time: every episode of a batch of downloads
  /// asks at once.
  static final _loading = <String, Future<List>>{};

  Future<List> _load() async {
    final file = File(p.join((await _directory()).path, 'bangumi_names.json'));
    return _loading[file.path] ??= _read(file).whenComplete(() {
      _loading.remove(file.path);
    });
  }

  Future<List> _read(File file) async {
    if (await file.exists() &&
        DateTime.now().difference(await file.lastModified()).inDays < 7) {
      try {
        return jsonDecode(await file.readAsString()) as List;
      } on FormatException {
        // Cut off while it was written: fetched again.
      }
    }
    final bytes = await net.bytes(
      Uri.parse('https://cdn.jsdelivr.net/npm/bangumi-data@0.3/dist/data.json'),
      within: const Duration(seconds: 30),
    );
    // Eight megabytes are read away from the thread that draws.
    final kept = await Isolate.run(() => trimBangumiData(bytes));
    await file.parent.create(recursive: true);
    final written = File('${file.path}.new');
    await written.writeAsString(kept);
    await written.rename(file.path);
    return jsonDecode(kept) as List;
  }
}

/// What of bangumi-data is kept: each anime with a Chinese name, its names and
/// the ids that are asked about.
String trimBangumiData(List<int> bytes) {
  final items = jsonDecode(utf8.decode(bytes))['items'] as List;
  return jsonEncode([
    for (final item in items)
      if (item['titleTranslate']?['zh-Hans'] case final List zh
          when zh.isNotEmpty)
        {
          'zh': zh.first,
          'names': [
            item['title'],
            for (final list in (item['titleTranslate'] as Map).values)
              ...list as List,
          ],
          'ids': {
            for (final site in item['sites'] as List? ?? const [])
              if (const {'mal', 'anilist', 'bilibili'}.contains(site['site']))
                site['site']: '${site['id']}',
          },
        },
  ]);
}
