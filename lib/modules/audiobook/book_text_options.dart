import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/audiobook/book_listen_state.dart';
import 'package:mangayomi/modules/audiobook/book_sentences.dart';
import 'package:mangayomi/modules/audiobook/book_text_files.dart';
import 'package:mangayomi/modules/audiobook/local_books.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/book_voice/book_voice.dart';
import 'package:mangayomi/services/book_voice/heard_text.dart';
import 'package:mangayomi/services/book_voice/listening.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// Asks where the text of the book whose file [playing] is comes from: a file,
/// or a book of this device to be listened for. [onAdded] once there is one.
Future<void> addBookText(
  BuildContext context,
  Chapter playing, {
  required Duration Function() place,
  VoidCallback? onAdded,
}) async {
  final l10n = context.l10n;
  final pick = await showShioriSheet<Future<bool> Function()>(
    context,
    title: l10n.sound_text_add,
    builder: (_) => _Sources(
      playing: playing,
      fromFiles: () => _fromFiles(l10n, playing, place),
      fromBook: (book) => _fromBook(l10n, playing, place, book),
    ),
  );
  if (pick == null) return;
  try {
    if (await pick()) onAdded?.call();
  } catch (error) {
    botToast('$error');
  }
}

Future<bool> _fromFiles(
  AppLocalizations l10n,
  Chapter playing,
  Duration Function() place,
) async {
  // Any file: iOS knows no type for most of these.
  final picked = await FilePicker.pickFiles(
    linuxOptions: const LinuxOptions(lockParentWindow: true),
  );
  if (picked.isEmpty) return false;
  final files = [
    for (final file in picked)
      if (file.path case final path?) (path: path, name: file.name),
  ];
  final book = files.where((f) => hasSections(f.name)).firstOrNull;
  if (book != null) {
    final name = p.basenameWithoutExtension(book.name);
    return _listenFor(l10n, playing, place, book.path, name);
  }
  if (!files.any((f) => isTextFile(f.name))) {
    botToast(l10n.sound_text_bad);
    return false;
  }
  final manga = playing.manga.value!;
  manga.chapters.loadSync();
  final all = await keepBookTexts(
    files,
    files: manga.chaptersInOrder(),
    playing: playing,
  );
  if (!all) botToast(l10n.sound_text_bad);
  return all || BookVoice.instance.text(playing).text != null;
}

Future<bool> _fromBook(
  AppLocalizations l10n,
  Chapter playing,
  Duration Function() place,
  LocalBook book,
) async => _listenFor(
  l10n,
  playing,
  place,
  await bringLocalFile(book.chapter),
  book.title,
);

/// Takes the book at [path] as the text of [playing]'s title and starts to
/// listen for it.
Future<bool> _listenFor(
  AppLocalizations l10n,
  Chapter playing,
  Duration Function() place,
  String path,
  String name,
) async {
  final languages = await HeardText.languages();
  if (languages.isEmpty) {
    botToast(l10n.sound_listen_elsewhere);
    return false;
  }
  final book = await readBookSentences(path);
  if (book == null) {
    botToast(l10n.sound_listen_book_bad);
    return false;
  }
  final language = listeningLanguage(
    languages,
    book.language,
    traditional: book.traditional,
  );
  if (language == null) {
    botToast(l10n.sound_listen_language);
    return false;
  }
  BookListening.instance.cancel();
  BookVoice.instance.keepBook(playing.mangaId!, (
    name: name,
    language: language,
    sentences: book.sentences,
  ));
  listenOn(playing, place());
  return true;
}

/// Where a text can come from. What is tapped is done once the sheet has left.
class _Sources extends StatefulWidget {
  const _Sources({
    required this.playing,
    required this.fromFiles,
    required this.fromBook,
  });

  final Chapter playing;
  final Future<bool> Function() fromFiles;
  final Future<bool> Function(LocalBook book) fromBook;

  @override
  State<_Sources> createState() => _SourcesState();
}

class _SourcesState extends State<_Sources> {
  late final Future<({bool listens, bool sound, List<LocalBook> books})>
  _found = _find();

  Future<({bool listens, bool sound, List<LocalBook> books})> _find() async {
    final listens = (await HeardText.languages()).isNotEmpty;
    if (!listens) return (listens: false, sound: false, books: <LocalBook>[]);
    final manga = widget.playing.manga.value!;
    manga.chapters.loadSync();
    // A local book's files are here, or iCloud fetches them when listened to.
    var sound = manga.isLocalArchive ?? false;
    for (final file in manga.chaptersInOrder()) {
      if (sound) break;
      sound = await soundOnDevice(file) != null;
    }
    return (listens: true, sound: sound, books: localBooks(manga.name ?? ''));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.shiori;
    Widget words(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s16,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, style: t.text.meta.copyWith(color: t.color.fgMuted)),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShioriListRow(
          title: l10n.sound_from_files,
          leading: const Icon(Symbols.folder_open_rounded),
          onTap: () => Navigator.pop(context, widget.fromFiles),
        ),
        FutureBuilder(
          future: _found,
          builder: (context, snapshot) {
            final found = snapshot.data;
            if (found == null) {
              return const Padding(
                padding: EdgeInsets.all(ShioriSpace.s24),
                child: ShioriLoading(),
              );
            }
            if (!found.listens) return words(l10n.sound_listen_elsewhere);
            if (found.books.isEmpty) return words(l10n.sound_listen_no_books);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!found.sound) words(l10n.sound_listen_download),
                for (final book in found.books)
                  ShioriListRow(
                    title: book.title,
                    titleMaxLines: 2,
                    subtitle: book.file,
                    dimmed: !found.sound,
                    leading: const Icon(Symbols.menu_book_rounded),
                    onTap: found.sound
                        ? () => Navigator.pop(
                            context,
                            () => widget.fromBook(book),
                          )
                        : null,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// What can be done with the text of [playing]: shown or not, where it comes
/// from, listening, and taking it away.
Future<void> showBookTextOptions(
  BuildContext context, {
  required Chapter playing,
  required String? soundPath,
  required Duration Function() place,
  required bool shown,
  required ValueChanged<bool> onShown,
}) async {
  final title = playing.mangaId!;
  final book = BookVoice.instance.book(title);
  final text = await bookTextOf(playing, soundPath);
  if (!context.mounted) return;
  // The sheet leaves before what it opened does, so that needs the page's own.
  final page = context;
  await showShioriSheet<void>(
    context,
    title: context.l10n.text,
    builder: (sheet) {
      final l10n = sheet.l10n;
      void run(VoidCallback action) {
        Navigator.pop(sheet);
        action();
      }

      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShioriListRow(
            title: shown ? l10n.sound_text_cover : l10n.sound_text_show,
            leading: Icon(
              shown ? Symbols.image_rounded : Symbols.lyrics_rounded,
            ),
            onTap: () => run(() => onShown(!shown)),
          ),
          ShioriListRow(
            title: text == null && book == null
                ? l10n.sound_text_add
                : l10n.sound_text_replace,
            subtitle: book?.name ?? text?.source,
            leading: const Icon(Symbols.file_open_rounded),
            onTap: () => run(
              () => unawaited(
                addBookText(
                  page,
                  playing,
                  place: place,
                  onAdded: () => onShown(true),
                ),
              ),
            ),
          ),
          if (book != null && BookVoice.instance.listened(title) < 1)
            ListenableBuilder(
              listenable: listenChanges,
              builder: (context, _) {
                final running = BookListening.instance.title == title;
                return ShioriListRow(
                  title: running
                      ? l10n.sound_listen_stop
                      : l10n.sound_listen_go_on,
                  subtitle: listenWords(l10n, title),
                  leading: Icon(
                    running
                        ? Symbols.stop_circle_rounded
                        : Symbols.play_circle_rounded,
                  ),
                  onTap: running
                      ? BookListening.instance.stop
                      : mayListen(title)
                      ? () => listenOn(playing, place())
                      : null,
                );
              },
            ),
          if (text != null || book != null)
            ShioriListRow(
              title: l10n.sound_text_remove,
              leading: const Icon(Symbols.delete_rounded),
              onTap: () => run(() {
                BookListening.instance.cancel();
                BookVoice.instance.keepBook(title, null);
                BookVoice.instance.keepText(playing, null);
              }),
            ),
        ],
      );
    },
  );
}
