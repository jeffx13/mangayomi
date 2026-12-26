// Kept on this device for each chapter and language.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/lookup_translate.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/google_translate.dart';
import 'package:mangayomi/modules/lookup/keyed_translators.dart';
import 'package:mangayomi/modules/lookup/ai_translator.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

typedef SendLines = Future<List<String>> Function(
  List<String> lines,
  String source,
);

/// '' for a line in [target] already; what is missing from the result failed.
Future<({Map<String, String> done, TranslateFailure? failure})> translateLines(
  List<String> lines, {
  required String by,
  required String lang,
  required String target,
  required SendLines send,
  required int perRequest,
  required int characters,
  required int parallel,
}) async {
  final done = <String, String>{};
  final bySource = <String, List<String>>{};
  for (final line in lines.toSet()) {
    final source = sourceLanguage(lang, line);
    if (source.isNotEmpty && baseLanguage(source) == baseLanguage(target)) {
      done[line] = '';
    } else {
      (bySource[source] ??= []).add(line);
    }
  }
  final batches = <(String, List<String>)>[];
  for (final MapEntry(key: source, value: own) in bySource.entries) {
    var batch = <String>[];
    var length = 0;
    for (final line in own) {
      if (batch.isNotEmpty &&
          (batch.length >= perRequest || length + line.length > characters)) {
        batches.add((source, batch));
        batch = [];
        length = 0;
      }
      batch.add(line);
      length += line.length;
    }
    batches.add((source, batch));
  }
  var next = 0;
  TranslateFailure? failure;
  Future<void> work() async {
    while (failure == null && next < batches.length) {
      final (source, batch) = batches[next++];
      try {
        final out = await send(batch, source);
        if (out.length != batch.length) {
          throw TranslateFailure(by, 'error', detail: 'lines missing');
        }
        for (var i = 0; i < batch.length; i++) {
          done[batch[i]] = out[i] == batch[i] ? '' : out[i];
        }
      } catch (e) {
        final f = failureOf(by, e);
        // Those that came whole are kept, so they are not paid for again.
        if (e is TranslateCut) {
          for (var i = 0; i < e.whole.length; i++) {
            done[batch[i]] = e.whole[i] == batch[i] ? '' : e.whole[i];
          }
          final rest = batch.sublist(e.whole.length);
          if (f.kind != 'stopped' && rest.length < batch.length) {
            if (rest.isNotEmpty) batches.insert(next, (source, rest));
            continue;
          }
        }
        if (f.kind == 'same') {
          for (final line in batch) {
            done[line] = '';
          }
        } else {
          failure ??= f;
        }
      }
    }
  }

  await Future.wait([
    for (var i = 0; i < math.min(parallel, batches.length); i++) work(),
  ]);
  return (done: done, failure: failure);
}

Future<({Map<String, String> done, TranslateFailure? failure})>
translateParagraphLines(
  List<String> lines, {
  required String by,
  required String lang,
  required String target,
  required BookReaderOptions o,
  Future<void>? stop,
}) async {
  await LookupKeys.load();
  if (!translatorReady(by, o)) {
    return (done: <String, String>{}, failure: TranslateFailure(by, 'key'));
  }
  Future<String> one(String line, String source) async =>
      (await translateWith(by, line, lang: source, target: target, o: o)).text;
  final (
    SendLines send,
    int perRequest,
    int characters,
    int parallel,
  ) = switch (by) {
    'deepl' => (
      (batch, source) => deeplMany(
        batch,
        target,
        key: LookupKeys.get(LookupKeys.deepl),
        source: source,
      ),
      40,
      12000,
      2,
    ),
    'azure' => (
      (batch, source) => azureMany(
        batch,
        target,
        key: LookupKeys.get(LookupKeys.azure),
        region: o.azureRegion,
        source: source,
      ),
      40,
      8000,
      2,
    ),
    'ai' => (
      (batch, source) => _pastLimits(
        () => aiMany(batch, target, config: askConfig(o), stop: stop),
        stop,
      ),
      20,
      2500,
      1,
    ),
    'apple' => (
      (batch, source) async => [await one(batch.single, source)],
      1,
      12000,
      1,
    ),
    _ => (
      (batch, source) => googleMany(batch, target, source: source),
      30,
      1400,
      2,
    ),
  };
  return translateLines(
    lines,
    by: by,
    lang: lang,
    target: target,
    send: send,
    perRequest: perRequest,
    characters: characters,
    parallel: parallel,
  );
}

/// Asks again once a limit that frees within the minute has.
Future<List<String>> _pastLimits(
  Future<List<String>> Function() ask,
  Future<void>? stop,
) async {
  var stopped = false;
  unawaited(stop?.then((_) => stopped = true));
  for (var waits = 0; ; waits++) {
    try {
      return await ask();
    } on AiTranslateFailure catch (e) {
      final until = e.resumes;
      if (until == null || waits > 2) rethrow;
      await Future.any([
        Future<void>.delayed(until.difference(DateTime.now())),
        ?stop,
      ]);
      if (stopped) throw const TranslateFailure('ai', 'stopped');
    }
  }
}

Future<File> translationsFile(
  int mangaId,
  String chapter,
  String target,
) async => File(
  p.join(
    (await getApplicationSupportDirectory()).path,
    'translations',
    '$mangaId',
    '${sha1.convert(utf8.encode(chapter))}.$target.json',
  ),
);

Future<Map<String, String>> readTranslations(File file) async {
  try {
    return Map<String, String>.from(
      jsonDecode(await file.readAsString()) as Map,
    );
  } catch (_) {
    return {}; // none yet, or cut off as it was written
  }
}

Future<void> saveTranslations(File file, Map<String, String> more) async {
  final all = {...await readTranslations(file), ...more};
  await file.parent.create(recursive: true);
  // Through a temporary file, so a kill mid-write leaves what was kept.
  final temporary = File('${file.path}.tmp');
  await temporary.writeAsString(jsonEncode(all), flush: true);
  await temporary.rename(file.path);
}

Future<void> deleteStrayTranslations(
  Directory support,
  bool Function(int mangaId) exists,
) async {
  final kept = Directory(p.join(support.path, 'translations'));
  if (!await kept.exists()) return;
  await for (final title in kept.list()) {
    final id = int.tryParse(p.basename(title.path));
    if (id != null && !exists(id)) await title.delete(recursive: true);
  }
}
