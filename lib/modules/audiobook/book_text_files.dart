import 'dart:io';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/audiobook/subtitle_sentences.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/book_voice/listening.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/text_decoder.dart';
import 'package:path/path.dart' as p;

/// The files a book's text is taken from.
const textExtensions = ['srt', 'vtt', 'lrc', 'ass', 'ssa'];

bool isTextFile(String path) => textExtensions.contains(
  p.extension(path).toLowerCase().replaceFirst('.', ''),
);

/// The sentences of the subtitle file at [path]; null where it has none.
Future<BookText?> readBookText(String path, {String? name}) async {
  try {
    final sentences = sentencesOf(
      parseSubtitleLines(decodeText(await File(path).readAsBytes())),
    );
    return sentences.isEmpty
        ? null
        : (source: name ?? p.basename(path), sentences: sentences);
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'book_text');
    return null;
  }
}

/// The subtitle file beside the sound at [soundPath], by the same name.
Future<String?> textBeside(String soundPath) async {
  final base = p.withoutExtension(soundPath);
  for (final extension in textExtensions) {
    for (final ending in [extension, extension.toUpperCase()]) {
      final path = '$base.$ending';
      if (await File(path).exists()) return path;
    }
  }
  return null;
}

/// The text of [file], whose sound lies at [soundPath]: the one picked for it,
/// else the one beside it, unless it was taken away.
Future<BookText?> bookTextOf(Chapter file, String? soundPath) async {
  final (:text, :removed) = BookVoice.instance.text(file);
  // With a book to listen for, its words are the text.
  if (text != null ||
      removed ||
      soundPath == null ||
      BookVoice.instance.hasBook(file.mangaId!)) {
    return text;
  }
  final beside = await textBeside(soundPath);
  return beside == null ? null : readBookText(beside);
}

/// A picked file: where it is and what it is called.
typedef Picked = ({String path, String name});

/// Keeps each of [picked] for the file of the book it names: by its name, else
/// in order where there is one for each, else the one playing. The first that
/// holds text takes the place of a book listened for. False where one of them
/// holds none.
Future<bool> keepBookTexts(
  List<Picked> picked, {
  required List<Chapter> files,
  required Chapter playing,
}) async {
  String base(String path) => p.basenameWithoutExtension(path).toLowerCase();
  final ordered = [...picked]
    ..sort((a, b) => base(a.name).compareTo(base(b.name)));
  var all = true, replaced = false;
  for (final (i, one) in ordered.indexed) {
    final named = files
        .where((f) => base(f.archivePath ?? f.name ?? '') == base(one.name))
        .firstOrNull;
    final file =
        named ??
        (ordered.length == files.length && files.length > 1
            ? files[i]
            : playing);
    final text = isTextFile(one.name)
        ? await readBookText(one.path, name: one.name)
        : null;
    if (text == null) {
      all = false;
    } else {
      if (!replaced) {
        BookListening.instance.cancel();
        BookVoice.instance.keepBook(playing.mangaId!, null);
        replaced = true;
      }
      BookVoice.instance.keepText(file, text);
    }
  }
  return all;
}
