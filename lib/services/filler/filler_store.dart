import 'dart:convert';
import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/filler/filler_list.dart';
import 'package:mangayomi/services/filler/filler_match.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// [value] is null where the site has no such page; [asked] is in epoch ms.
typedef _Page = ({int asked, Object? value});

/// The site's robots.txt asks for this much between two requests.
const _crawlDelay = Duration(seconds: 10);
const _afterFailure = Duration(hours: 1);
const _month = Duration(days: 30);
const _list = 'shows';

bool _webInfoOn() => settingsRepository.current.webEpisodeInfo ?? true;

/// The filler episodes of titles' shows; what the site answered is kept on the
/// device.
class FillerStore {
  FillerStore({
    this._directory = getApplicationCacheDirectory,
    this._now = DateTime.now,
    this._pause = Future<void>.delayed,
    this._allowed = _webInfoOn,
  });

  final Future<Directory> Function() _directory;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _pause;
  final bool Function() _allowed;

  /// By page: [_list] or a show's slug.
  final _pages = <String, _Page>{};
  final _failed = <String, DateTime>{};
  final _found = <int, ({String name, Set<int> filler})>{};
  Future<void> _turn = Future.value();
  DateTime? _askedLast;

  /// What was last found for [manga].
  Set<int> peek(Manga manga) {
    final found = _found[manga.id];
    return found != null && found.name == manga.name ? found.filler : const {};
  }

  /// The pure filler episodes of [manga] by what is kept, however old; asks
  /// nothing. [names] are what else its show is called.
  Future<Set<int>> load(
    Manga manga,
    Iterable<String> names,
    Iterable<Chapter> chapters,
  ) => _look(manga, names, chapters, ask: false);

  /// [load], asking the site for what is missing or too old. A failure leaves
  /// what was kept.
  Future<Set<int>> refresh(
    Manga manga,
    Iterable<String> names,
    Iterable<Chapter> chapters,
  ) => _look(manga, names, chapters, ask: true);

  Future<Set<int>> _look(
    Manga manga,
    Iterable<String> names,
    Iterable<Chapter> chapters, {
    required bool ask,
  }) async {
    if (!hasWebShow(manga)) return const {};
    Set<int> found(Set<int> filler) {
      _found[manga.id!] = (name: manga.name!, filler: filler);
      return filler;
    }

    final numbers = titleNumbers(manga.name!, chapters);
    if (numbers == null) return found(const {});
    final shows = (await _page(_list, ask))?.value as List<FillerListing>?;
    if (shows == null) return peek(manga);
    final candidates = fillerCandidates([manga.name!, ...names], shows);
    // So many of one name are not told apart by their numbers.
    if (candidates.length > 3) return found(const {});
    final fitting = <FillerEpisodes>[];
    for (final show in candidates) {
      final page = await _page(show.slug, ask);
      // Unknown, so it can't be ruled out.
      if (page == null) return peek(manga);
      if (page.value case final FillerEpisodes episodes
          when fillerFits(numbers, episodes, now: _now())) {
        fitting.add(episodes);
      }
    }
    return found(fitting.length == 1 ? fitting.single.filler : const {});
  }

  bool _isFresh(_Page page) {
    final keep = switch (page.value) {
      final FillerEpisodes show
          when show.lastAired != null &&
              _now().difference(show.lastAired!) > const Duration(days: 365) =>
        const Duration(days: 182),
      FillerEpisodes() => const Duration(days: 14),
      _ => _month,
    };
    return _now().millisecondsSinceEpoch - page.asked < keep.inMilliseconds;
  }

  Future<_Page?> _page(String name, bool ask) async {
    final kept = await _kept(name);
    if (!ask || kept != null && _isFresh(kept)) return kept;
    // One request at a time.
    final answer = _turn.then((_) => _ask(name));
    _turn = answer;
    return answer;
  }

  Future<_Page?> _ask(String name) async {
    final kept = _pages[name];
    // Asked for while this one waited.
    if (kept != null && _isFresh(kept)) return kept;
    final failed = _failed[name];
    if (failed != null && _now().difference(failed) < _afterFailure) {
      return kept;
    }
    try {
      if (_askedLast case final last?) {
        final wait = _crawlDelay - _now().difference(last);
        if (wait > Duration.zero) await _pause(wait);
      }
      if (!_allowed()) return kept;
      final String? body;
      try {
        body = await fetchFillerPage(name == _list ? null : name);
      } finally {
        _askedLast = _now();
      }
      final Object? value;
      if (name == _list) {
        final shows = body == null ? null : await readShowList(body);
        if (shows == null || shows.isEmpty) {
          throw const FormatException('no list of shows');
        }
        value = shows;
      } else {
        value = body == null ? null : await readShow(body);
        if (body != null && value == null) {
          throw FormatException('no episodes of $name');
        }
      }
      final page = (asked: _now().millisecondsSinceEpoch, value: value);
      _pages[name] = page;
      await _write(name, page);
      return page;
    } catch (error) {
      _failed[name] = _now();
      AppLogger.log('[filler] $error', logLevel: LogLevel.warning);
      return _pages[name];
    }
  }

  Future<File> _file(String name) async =>
      File(p.join((await _directory()).path, 'filler', '$name.json'));

  Future<_Page?> _kept(String name) async {
    if (_pages[name] case final page?) return page;
    try {
      final json = jsonDecode(await (await _file(name)).readAsString()) as Map;
      final value = switch (json['value']) {
        final List shows => <FillerListing>[
          for (final [slug as String, title as String] in shows.cast<List>())
            (slug: slug, name: title),
        ],
        final Map show => (
          filler: {...(show['filler'] as List).cast<int>()},
          mixed: {...(show['mixed'] as List).cast<int>()},
          count: show['count'] as int,
          lastAired: DateTime.tryParse(show['lastAired'] as String? ?? ''),
        ),
        _ => null,
      };
      return _pages[name] ??= (asked: json['asked'] as int, value: value);
    } catch (_) {
      // None yet, or unreadable: asked for again.
      return null;
    }
  }

  Future<void> _write(String name, _Page page) async {
    final value = switch (page.value) {
      final List<FillerListing> shows => [
        for (final (:slug, :name) in shows) [slug, name],
      ],
      final FillerEpisodes show => {
        'filler': [...show.filler],
        'mixed': [...show.mixed],
        'count': show.count,
        'lastAired': ?show.lastAired?.toIso8601String(),
      },
      _ => null,
    };
    final file = await _file(name);
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({'asked': page.asked, 'value': value}),
      flush: true,
    );
    await temporary.rename(file.path);
  }
}

final fillerStore = FillerStore();
