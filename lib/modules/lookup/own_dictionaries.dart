// The dictionaries the reader added: where they lie, adding and removing.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/japanese_forms.dart';
import 'package:mangayomi/modules/lookup/translations.dart' show hasCjk;
import 'package:mangayomi/modules/lookup/yomitan.dart';
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:path_provider/path_provider.dart';

/// Its [id] comes from its title, so another device's order names it too.
class OwnDictionary {
  const OwnDictionary({
    required this.id,
    required this.title,
    required this.group,
    required this.bytes,
    required this.terms,
    required this.ranks,
  });

  final String id, title, group;
  final int bytes;

  /// Whether it has entries, and how common words are.
  final bool terms, ranks;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'group': group,
    'bytes': bytes,
    'terms': terms,
    'ranks': ranks,
  };

  factory OwnDictionary.fromJson(Map<String, dynamic> j) => OwnDictionary(
    id: j['id'] as String,
    title: j['title'] as String,
    group: j['group'] as String,
    bytes: j['bytes'] as int,
    terms: j['terms'] as bool,
    ranks: j['ranks'] as bool,
  );
}

bool isOwnDictionary(String id) => id.startsWith('own-');

/// An import under way: [done] goes from 0 to 1.
class DictionaryImport {
  final done = ValueNotifier<double>(0);
  bool _cancelled = false;

  /// The file the packing thread looks for between the zip's parts.
  File? _stop;

  bool get cancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _stop?.createSync();
  }
}

class OwnDictionaries extends ChangeNotifier {
  /// [folder] is the app's own, unless a test gives one.
  OwnDictionaries({Future<Directory> Function()? folder})
    : _folder = folder ?? _appFolder;

  static Future<Directory> _appFolder() async => Directory(
    '${(await getApplicationSupportDirectory()).path}/dictionaries/own',
  );

  final Future<Directory> Function() _folder;
  final _all = <OwnDictionary>[];
  final _leaving = <String>{};
  final _open = <String, YomitanDictionary>{};
  Future<void>? _loading;

  /// The import under way, which goes on when its page is left.
  final importing = ValueNotifier<DictionaryImport?>(null);

  List<OwnDictionary> get all => [
    for (final d in _all)
      if (!_leaving.contains(d.id)) d,
  ];

  OwnDictionary? byId(String id) => all.where((d) => d.id == id).firstOrNull;

  Future<void> load() => _loading ??= () async {
    try {
      final folder = await _folder();
      if (!folder.existsSync()) return;
      // Left by an import the app ended in the middle of.
      for (final name in const [
        'import.part',
        'import.part.data',
        'import.part.stop',
      ]) {
        final left = File('${folder.path}/$name');
        if (left.existsSync()) left.deleteSync();
      }
      for (final file in folder.listSync().whereType<File>()) {
        if (!file.path.endsWith('.json')) continue;
        try {
          final d = OwnDictionary.fromJson(
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
          );
          if (File('${folder.path}/${d.id}.bin').existsSync()) _all.add(d);
        } catch (e) {
          debugPrint('own dictionary ${file.path}: $e');
        }
      }
      _sort();
      if (_all.isNotEmpty) notifyListeners();
    } catch (e) {
      debugPrint('own dictionaries: $e');
    }
  }();

  void _sort() => _all.sort(
    (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
  );

  Future<YomitanDictionary?> reader(String id) async {
    await load();
    if (byId(id) == null) return null;
    final path = '${(await _folder()).path}/$id.bin';
    var open = _open[id];
    if (open == null) {
      open = YomitanDictionary.open(path);
      if (open != null) _open[id] = open;
    }
    return open;
  }

  /// Packs the zip on a thread of its own; [tab] is its language where neither
  /// it nor its words say. Null when cancelled; throws [YomitanRefused].
  Future<OwnDictionary?> add(
    String zip, {
    required String tab,
    required DictionaryImport job,
  }) async {
    importing.value = job;
    try {
      return await _add(zip, tab: tab, job: job);
    } finally {
      importing.value = null;
    }
  }

  Future<OwnDictionary?> _add(
    String zip, {
    required String tab,
    required DictionaryImport job,
  }) async {
    await load();
    final folder = await _folder();
    await folder.create(recursive: true);
    await excludeFromBackup(folder.path);
    final part = '${folder.path}/import.part';
    final stop = job._stop = File('$part.stop');
    if (stop.existsSync()) stop.deleteSync();
    if (job.cancelled) return null;
    final port = ReceivePort();
    final result = Completer<Object?>();
    port.listen((message) {
      if (message is double) {
        job.done.value = message;
      } else if (!result.isCompleted) {
        // A thread that died says null.
        result.complete(message);
      }
    });
    try {
      await Isolate.spawn(_pack, (
        port.sendPort,
        zip,
        part,
      ), onExit: port.sendPort);
      final message = await result.future;
      if (job.cancelled) return null;
      if (message is! PackedDictionary) {
        throw YomitanRefused(
          message is YomitanFault ? message : YomitanFault.broken,
        );
      }
      final id =
          'own-${sha1.convert(utf8.encode(message.title)).toString().substring(0, 12)}';
      final group =
          message.group ?? (const {'en', 'other'}.contains(tab) ? tab : 'en');
      _open.remove(id)?.close();
      final file = File(part).renameSync('${folder.path}/$id.bin');
      final added = OwnDictionary(
        id: id,
        title: message.title,
        group: group,
        bytes: file.lengthSync(),
        terms: message.terms,
        ranks: message.ranks,
      );
      File('${folder.path}/$id.json')
          .writeAsStringSync(jsonEncode(added.toJson()));
      _all
        ..removeWhere((d) => d.id == id)
        ..add(added);
      _leaving.remove(id);
      _sort();
      notifyListeners();
      return added;
    } finally {
      port.close();
      // What a cancelled or failed import left.
      for (final left in [part, '$part.data', stop.path]) {
        try {
          if (File(left).existsSync()) File(left).deleteSync();
        } on FileSystemException {
          // The next import writes over it.
        }
      }
    }
  }

  /// Gone from the lists at once; [remove] deletes it, [putBack] does not.
  void hide(String id) {
    _leaving.add(id);
    notifyListeners();
  }

  void putBack(String id) {
    _leaving.remove(id);
    notifyListeners();
  }

  Future<void> remove(String id) async {
    // Added again meanwhile.
    if (!_leaving.contains(id)) return;
    _open.remove(id)?.close();
    _all.removeWhere((d) => d.id == id);
    _leaving.remove(id);
    final folder = await _folder();
    for (final name in ['$id.json', '$id.bin']) {
      final file = File('${folder.path}/$name');
      if (file.existsSync()) file.deleteSync();
    }
    notifyListeners();
  }

  /// [word] of the language [group] in the dictionary [id], by its base form
  /// too where that is Japanese. Null when it has none.
  Future<WordEntry?> lookup(String id, String word, String group) async {
    final d = await reader(id);
    if (d == null) return null;
    try {
      var found = d.lookup(word);
      String? base;
      if (found.isEmpty && group == 'ja') {
        for (final form in japaneseForms(word)) {
          found = [
            for (final e in d.lookup(form.base))
              if (isOfKind(e.rules, form.kind)) e,
          ];
          if (found.isEmpty) continue;
          base = found.first.term;
          break;
        }
      }
      // A form that only names its word shows that word's entries.
      final of = found.where((e) => e.senses.isEmpty && e.of.isNotEmpty);
      if (of.length == found.length && found.isNotEmpty) {
        base = of.first.of;
        found = d.lookup(base);
      }
      return ownEntry(id, word, group, found, base: base);
    } on FileSystemException {
      // Removed meanwhile.
      return null;
    }
  }
}

/// As the other dictionaries' entries. What a Chinese reader reads is a
/// meaning, anything else a definition.
WordEntry? ownEntry(
  String id,
  String word,
  String group,
  List<YomitanEntry> found, {
  String? base,
}) {
  final senses = <DictSense>[];
  final of = base == null ? null : (base: base, form: '');
  for (final e in found) {
    for (final s in e.senses) {
      final meaning = group == 'en' && hasCjk(s.text);
      senses.add(
        DictSense(
          e.tags,
          meaning ? s.text : '',
          definition: meaning ? '' : s.text,
          example: s.example.isEmpty ? null : s.example,
          exampleMeaning: s.exampleMeaning.isEmpty ? null : s.exampleMeaning,
          of: of,
        ),
      );
    }
  }
  if (senses.isEmpty) return null;
  final reading = found.first.reading;
  return WordEntry(
    word: word,
    source: id,
    base: base,
    reading: reading,
    senses: senses,
  );
}

/// Replaced in widget tests.
OwnDictionaries ownDictionaries = OwnDictionaries();

void _pack((SendPort, String, String) message) {
  final (port, zip, out) = message;
  try {
    port.send(
      packYomitan(
        zip,
        out,
        onProgress: port.send,
        stopped: File('$out.stop').existsSync,
      ),
    );
  } on YomitanStopped {
    port.send(null);
  } on YomitanRefused catch (e) {
    port.send(e.fault);
  } catch (e) {
    debugPrint('dictionary import: $e');
    port.send(YomitanFault.broken);
  }
}
