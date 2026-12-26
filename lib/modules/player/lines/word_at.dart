import 'dart:ui' show TextDirection;

import 'package:intl/intl.dart' show Bidi;
import 'package:mangayomi/modules/lookup/lookup_sources.dart';

/// The way [line] is read, which is its language's and not the app's.
TextDirection directionOf(String line) =>
    Bidi.detectRtlDirectionality(line) ? TextDirection.rtl : TextDirection.ltr;

final _character = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _letter = RegExp(r"^[\p{L}\p{M}\p{N}'’\-]$", unicode: true);

/// The word of [line] that holds the letter at [at]: between spaces and marks,
/// and in Chinese and Japanese the one [segment] finds, else the character.
/// Null on a mark or a space.
Future<(int, int)?> wordAt(
  String line,
  int at, {
  required Future<String?> Function(String line, int at) segment,
}) async {
  if (!isWordAt(line, at)) return null;
  if (_character.hasMatch(line[at])) {
    final word = await segment(line, at);
    if (word != null && word.isNotEmpty) {
      for (
        var i = line.indexOf(word);
        i >= 0 && i <= at;
        i = line.indexOf(word, i + 1)
      ) {
        if (at < i + word.length) return (i, i + word.length);
      }
    }
    return (at, at + 1);
  }
  bool part(int i) =>
      _letter.hasMatch(line[i]) && !_character.hasMatch(line[i]);
  var start = at, end = at + 1;
  while (start > 0 && part(start - 1)) {
    start--;
  }
  while (end < line.length && part(end)) {
    end++;
  }
  final word = line.substring(start, end);
  final term = lookupTerm(word);
  if (term.isEmpty) return null;
  final from = start + word.indexOf(term);
  return (from, from + term.length);
}

bool isWordAt(String line, int at) =>
    at >= 0 &&
    at < line.length &&
    (_character.hasMatch(line[at]) || _letter.hasMatch(line[at]));
