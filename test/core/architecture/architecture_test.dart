import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const _app = 'package:mangayomi/';

const _ofManga = ['modules/manga_reader/', 'modules/title/', 'modules/source/'];
const _ofVideo = ['modules/player/', 'modules/cast/'];
const _ofNovels = [
  'modules/novel_reader/',
  'modules/book_reader/',
  'modules/read_aloud/',
];

/// What starts the app, which nothing else may import.
const _start = ['main.dart', 'startup.dart'];

/// Folders under lib/, what none of their files may import, and why. The
/// layers are described in docs/architecture/ARCHITECTURE.md.
const _rules = [
  (
    ['models'],
    ['modules/', 'services/', 'providers/', 'repositories/db.dart', ..._start],
    'models are plain data',
  ),
  (
    ['utils', 'core'],
    ['modules/', 'router/router.dart', 'repositories/db.dart', ..._start],
    'what every feature uses knows none of them',
  ),
  (
    ['repositories'],
    [
      'modules/',
      'services/',
      'providers/',
      ..._start,
      'package:flutter_riverpod/',
    ],
    'repositories know the database and nothing above it',
  ),
  (
    ['services', 'eval'],
    ['modules/', 'repositories/db.dart', ..._start],
    'services work without a screen, and through repositories',
  ),
  (
    ['providers'],
    ['modules/', 'repositories/db.dart', ..._start],
    'the features share them',
  ),
  (
    ['modules', 'router'],
    ['repositories/db.dart', ..._start],
    'screens reach the database through repositories',
  ),
  (
    ['modules/reader_common'],
    [
      ..._ofManga,
      ..._ofVideo,
      ..._ofNovels,
      'modules/more/',
      'modules/settings/',
    ],
    'the readers and the player share it, so it depends on none of them',
  ),
  (
    [..._ofManga, 'modules/downloads/'],
    [..._ofVideo, ..._ofNovels],
    'the kinds of media stand apart',
  ),
  (
    _ofVideo,
    [..._ofManga, ..._ofNovels, 'modules/library/'],
    'the kinds of media stand apart',
  ),
  (_ofNovels, [..._ofManga, ..._ofVideo], 'the kinds of media stand apart'),
];

/// What an isolate of its own opens the database with.
const _exceptions = {
  'lib/services/source_workers.dart -> ${_app}repositories/db.dart',
};

/// The files under lib/, generated ones aside, with `/` in their paths.
final _files = [
  for (final file in Directory('lib').listSync(recursive: true))
    if (file is File &&
        file.path.endsWith('.dart') &&
        !file.path.endsWith('.g.dart'))
      p.split(file.path).join('/'),
];

final _import = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// [uri] as imported from [file], a relative one turned into the `package:`
/// form the rules are written in.
String _packageUri(String file, String uri) {
  if (uri.contains(':')) return uri;
  final target = p.posix.normalize(p.posix.join(p.posix.dirname(file), uri));
  return target.startsWith('lib/')
      ? '$_app${target.substring('lib/'.length)}'
      : uri;
}

final _imports = {
  for (final file in _files)
    file: [
      for (final match in _import.allMatches(File(file).readAsStringSync()))
        _packageUri(file, match.group(1)!),
    ],
};

/// The imports under lib/[folder] that begin with one of [forbidden].
List<String> _found(String folder, List<String> forbidden) => [
  for (final MapEntry(key: file, value: uris) in _imports.entries)
    if (file.startsWith(p.posix.join('lib', folder, '')))
      for (final uri in uris)
        if (forbidden.any(
          (f) => uri.startsWith(f.startsWith('package:') ? f : '$_app$f'),
        ))
          if (!_exceptions.contains('$file -> $uri')) '$file -> $uri',
];

void main() {
  test('relative imports are checked like package imports', () {
    for (final (file, uri, means) in [
      ('lib/models/chapter.dart', '../main.dart', 'main.dart'),
      ('lib/modules/title/a.dart', '../player/b.dart', 'modules/player/b.dart'),
      ('lib/models/chapter.dart', 'manga.dart', 'models/manga.dart'),
    ]) {
      expect(_packageUri(file, uri), '$_app$means');
    }
  });

  for (final (folders, forbidden, why) in _rules) {
    for (final folder in folders) {
      test('lib/$folder: $why', () {
        expect(
          Directory('lib/$folder').existsSync(),
          isTrue,
          reason: 'the folder moved, and its rule with it',
        );
        expect(_found(folder, forbidden), isEmpty);
      });
    }
  }

  test('lib/modules/widgets is for every feature, so it knows none', () {
    final features = [
      for (final folder in Directory('lib/modules').listSync())
        if (folder is Directory && p.basename(folder.path) != 'widgets')
          'modules/${p.basename(folder.path)}/',
    ];
    expect(_found('modules/widgets', features), isEmpty);
  });

  test('nothing below the screens takes a widget\'s ref or context', () {
    final found = <String>[];
    for (final (folder, type) in [
      ('repositories', RegExp(r'\b(WidgetRef|BuildContext)\b')),
      ('services', RegExp(r'\bWidgetRef\b')),
      ('eval', RegExp(r'\bWidgetRef\b')),
    ]) {
      for (final file in _files.where((f) => f.startsWith('lib/$folder/'))) {
        for (final (i, line) in File(file).readAsLinesSync().indexed) {
          if (!line.trim().startsWith('//') && type.hasMatch(line)) {
            found.add('$file:${i + 1}: ${line.trim()}');
          }
        }
      }
    }
    expect(found, isEmpty);
  });

  test('repositories watch the database so that no write is missed', () {
    // By `live`, or `heard` around what is watched lazily.
    final direct = RegExp(
      r'\.watch\(fire|\.watchObject\(|(?<!heard\([^;]*)\.watch(Object)?Lazy\(',
    );
    expect([
      for (final file in _files.where(
        (f) => f.startsWith('lib/repositories/') && !f.endsWith('_queue.dart'),
      ))
        for (final match in direct.allMatches(File(file).readAsStringSync()))
          '$file: ${match[0]}',
    ], isEmpty);
  });
}
