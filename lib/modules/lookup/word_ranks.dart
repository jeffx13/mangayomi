import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';

/// How common the words of a language are, made by tool/word_ranks.py.
class WordRanks {
  WordRanks(Uint8List packed)
    : _ranks = {
        for (final (i, line)
            in utf8.decode(gzip.decode(packed)).split('\n').indexed)
          for (final form in line.split('\t')) form: i + 1,
      };

  final Map<String, int> _ranks;

  static final _read = <String, Future<WordRanks>>{};

  /// Those of [language], "en" or "zh", read once.
  static Future<WordRanks> of(String language) => _read[language] ??= () async {
    final data = await rootBundle.load('assets/words/$language.txt.gz');
    final packed = Uint8List.sublistView(data);
    return Isolate.run(() => WordRanks(packed));
  }();

  /// 1 for the commonest word; null for what is not among the 20,000: a rarer
  /// word or a name. An English form counts as its word.
  int? rankOf(String word) => _ranks[word.toLowerCase().replaceAll('’', "'")];
}
