/// Listens to an audiobook once, a chapter at a time, and lines its book's
/// sentences up with what was heard.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/book_voice/heard_text.dart';
import 'package:mangayomi/services/book_voice/line_up.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/local_books/audio_tags.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/utils/chapter_marks.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:path/path.dart' as p;

/// Where [file]'s sound lies on this device; null for one that is only a
/// stream, or whose file is gone.
Future<String?> soundOnDevice(Chapter file) async {
  if (!file.manga.isLoaded) file.manga.loadSync();
  try {
    if (file.manga.value?.isLocalArchive ?? false) {
      final path = await bringLocalFile(file);
      return await File(path).exists() ? path : null;
    }
    if (downloadRepository.getByChapterId(file.id)?.isDownload == false) {
      return null;
    }
    final name = '${downloadName(file)}.mp4';
    for (final directory in await downloadDirectories(file)) {
      final path = p.join(directory.path, name);
      if (await File(path).exists()) return path;
    }
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'book_listening');
  }
  return null;
}

/// A file to listen to; [path] is null while iCloud keeps it off the device,
/// until its turn comes, and [length] zero where nothing tells it.
typedef _Sound = ({Chapter file, String? path, Duration length});

/// A stretch listened to at once; [to] is null for the rest of the file.
typedef _Part = ({_Sound sound, Duration from, Duration? to});

/// Longer chapters are heard in several goes, each kept at once.
const _longest = Duration(minutes: 15);

/// One book is listened to at a time, also with its page closed and, on iOS
/// 26, with the app away.
class BookListening extends ChangeNotifier {
  BookListening() {
    BookVoice.instance.addListener(_kept);
  }

  static final instance = BookListening();

  int? _title;

  /// The title being listened to.
  int? get title => _title;

  /// How far the language's model is fetched, while it is.
  double? get model => _model;
  double? _model;

  final _faults = <int, ListenFault>{};

  /// Why listening to [title] ended by itself.
  ListenFault? fault(int title) => _faults[title];

  /// How much of [title]'s sound has been listened to, from 0 to 1, what is
  /// being heard now with it.
  double done(int title) =>
      (BookVoice.instance.listened(title) + (title == _title ? _part : 0))
          .clamp(0, 1)
          .toDouble();
  double _part = 0;

  /// Counts the runs, so that one that was called off writes nothing more.
  int _run = 0;

  /// Where one is in the book: what is heard next is from there on.
  int? _file;
  Duration _place = Duration.zero;

  void at(int title, Chapter file, Duration place) {
    if (title != _title) return;
    _file = file.id;
    _place = place;
  }

  /// Takes up listening to the book of [manga] from [from] on. [byPerson] asks
  /// iOS to keep the app at it while away.
  Future<void> start(
    Chapter from, {
    Duration place = Duration.zero,
    bool byPerson = false,
  }) async {
    final id = from.mangaId!;
    final book = BookVoice.instance.book(id);
    if (book == null || _title == id) return;
    cancel();
    final run = ++_run;
    _title = id;
    _file = from.id;
    _place = place;
    _faults.remove(id);
    BookVoice.instance.keepStopped(id, false);
    BackgroundWork.begin(BackgroundWorkKind.listen);
    if (byPerson) BackgroundWork.startedByPerson(BackgroundWorkKind.listen);
    notifyListeners();
    try {
      await _listen(run, from, book);
    } on ListenError catch (error) {
      if (run == _run && error.fault != ListenFault.stopped) {
        _faults[id] = error.fault;
      }
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'book_listening');
      if (run == _run) _faults[id] = ListenFault.sound;
    } finally {
      if (run == _run) _end();
    }
  }

  /// Stops by hand: it waits until it is taken up again.
  void stop() {
    final id = _title;
    if (id == null) return;
    cancel();
    BookVoice.instance.keepStopped(id, true);
  }

  /// Ends what runs, keeping what was heard.
  void cancel() {
    if (_title == null) return;
    _run++;
    unawaited(HeardText.stop());
    _end();
  }

  void _end() {
    _title = null;
    _model = null;
    _part = 0;
    BackgroundWork.end(BackgroundWorkKind.listen);
    notifyListeners();
  }

  /// The title was removed, or its book, while it was listened to.
  void _kept() {
    final id = _title;
    if (id != null && !BookVoice.instance.hasBook(id)) cancel();
  }

  Future<List<_Sound>> _sounds(Chapter any) async {
    if (!any.manga.isLoaded) any.manga.loadSync();
    final manga = any.manga.value!;
    manga.chapters.loadSync();
    return [
      for (final file in manga.chaptersInOrder())
        if (await _away(file))
          (file: file, path: null, length: _lengthOf(file))
        else
          ?await _sound(file),
    ];
  }

  static Future<bool> _away(Chapter file) async {
    final path = file.archivePath ?? '';
    return path.isNotEmpty &&
        LocalDirectoryAccess.notDownloaded.contains(
          await resolveLocalArchivePath(path),
        );
  }

  static Duration _lengthOf(Chapter file) =>
      Duration(milliseconds: int.tryParse(file.duration ?? '') ?? 0);

  static Future<_Sound?> _sound(Chapter file) async {
    final path = await soundOnDevice(file);
    if (path == null) return null;
    var length = _lengthOf(file);
    if (length == Duration.zero) {
      length =
          (await readAudioTags(File(path), picture: false)).duration ??
          Duration.zero;
    }
    return (file: file, path: path, length: length);
  }

  /// The chapters of [sound], the long ones cut up.
  List<_Part> _parts(_Sound sound) {
    if (sound.length == Duration.zero) {
      return [(sound: sound, from: Duration.zero, to: null)];
    }
    final marks = BookVoice.instance.marks(sound.file);
    final starts = [
      Duration.zero,
      for (final (_, at) in marks ?? const <ChapterMark>[])
        if (at > 0 && at < sound.length.inMilliseconds)
          Duration(milliseconds: at),
      sound.length,
    ];
    return [
      for (var i = 0; i + 1 < starts.length; i++)
        for (var from = starts[i]; from < starts[i + 1]; from += _longest)
          (
            sound: sound,
            from: from,
            to: from + _longest < starts[i + 1]
                ? from + _longest
                : starts[i + 1],
          ),
    ];
  }

  bool _covered(_Part part) {
    final spans = BookVoice.instance.spans(part.sound.file);
    final to = part.to?.inMilliseconds;
    return spans.any(
      (s) => to == null || s.$1 <= part.from.inMilliseconds && s.$2 >= to,
    );
  }

  /// The first part not heard yet from where one is, going round.
  _Part? _next(List<_Part> parts) {
    var here = parts.indexWhere(
      (part) =>
          part.sound.file.id == _file && (part.to == null || part.to! > _place),
    );
    here = max(0, here);
    for (var i = 0; i < parts.length; i++) {
      final part = parts[(here + i) % parts.length];
      if (!_covered(part)) return part;
    }
    return null;
  }

  Future<void> _listen(int run, Chapter from, ListenBook book) async {
    final title = from.mangaId!;
    await HeardText.prepare(
      book.language,
      onModel: (part) {
        if (run != _run) return;
        _model = part;
        notifyListeners();
      },
    );
    if (run != _run) return;
    _model = null;
    final sounds = await _sounds(from);
    if (run != _run) return;
    if (sounds.isEmpty) throw const ListenError(ListenFault.nothing);
    await BookVoice.instance.readMarks([for (final s in sounds) s.file]);
    final parts = [for (final sound in sounds) ..._parts(sound)];
    var total = sounds.fold(Duration.zero, (all, s) => all + s.length);
    BookVoice.instance.keepTotal(title, total);
    notifyListeners();

    while (run == _run) {
      final part = _next(parts);
      if (part == null) return BookVoice.instance.keepFinished(title);
      final (:file, :path, length: _) = part.sound;
      if (path == null) {
        final here = await _sound(file);
        if (here != null) await BookVoice.instance.readMarks([file]);
        if (run != _run) return;
        bool ofFile(_Part other) => other.sound.file.id == file.id;
        final at = parts.indexWhere(ofFile);
        parts
          ..removeWhere(ofFile)
          ..insertAll(at, here == null ? const [] : _parts(here));
        total += (here?.length ?? Duration.zero) - part.sound.length;
        BookVoice.instance.keepTotal(title, total);
        continue;
      }
      final words = <HeardWord>[];
      var shown = DateTime.now();
      final reached = await HeardText.hear(
        path,
        language: book.language,
        from: part.from,
        to: part.to,
        onWords: (said) {
          words.addAll(said);
          if (run != _run || total == Duration.zero) return;
          final now = DateTime.now();
          if (now.difference(shown) < const Duration(seconds: 1)) return;
          shown = now;
          _part =
              max(0, said.last.to - part.from.inMilliseconds) /
              total.inMilliseconds;
          BackgroundWork.report(
            BackgroundWorkKind.listen,
            BackgroundWorkProgress(
              current: done(title),
              detail: file.manga.value?.name,
            ),
          );
          notifyListeners();
        },
      );
      if (run != _run) return;
      _part = 0;
      final stretch = (
        part.from.inMilliseconds,
        max((part.to ?? reached).inMilliseconds, part.from.inMilliseconds),
      );
      final spans = _joined([...BookVoice.instance.spans(file), stretch]);
      final whole = parts.every(
        (other) =>
            other.sound.file.id != file.id ||
            other.to == null ||
            spans.any(
              (s) =>
                  s.$1 <= other.from.inMilliseconds &&
                  s.$2 >= other.to!.inMilliseconds,
            ),
      );
      final sentences = await BookVoice.instance.lineUpHeard(
        file,
        stretch: stretch,
        said: words,
        book: book.sentences,
        whole: whole,
      );
      if (run != _run) return;
      if (sentences.isNotEmpty) {
        BookVoice.instance.keepText(file, (
          source: book.name,
          sentences: sentences,
        ), listened: true);
      }
      // Only now does the stretch count, so an app ended in between hears it
      // again.
      BookVoice.instance.keepSpans(file, spans);
      notifyListeners();
    }
  }
}

/// [spans] in order, those that touch made one.
List<(int, int)> _joined(List<(int, int)> spans) {
  spans.sort((a, b) => a.$1 - b.$1);
  final out = <(int, int)>[];
  for (final (from, to) in spans) {
    if (out.isNotEmpty && from <= out.last.$2) {
      out.last = (out.last.$1, max(out.last.$2, to));
    } else {
      out.add((from, to));
    }
  }
  return out;
}
