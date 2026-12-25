import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/say_word.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Empty fields get their defaults.
AnkiTarget ankiTarget(BookReaderOptions o) {
  final d = BookReaderOptions();
  String or(String v, String fallback) => v.isEmpty ? fallback : v;
  return (
    deck: or(o.ankiDeck, d.ankiDeck),
    noteType: or(o.ankiNoteType, d.ankiNoteType),
    front: or(o.ankiFront, d.ankiFront),
    back: or(o.ankiBack, d.ankiBack),
    profile: o.ankiProfile,
  );
}

/// AnkiMobile on iOS, AnkiConnect elsewhere.
Future<void> addToAnki(
  BuildContext context,
  WidgetRef ref,
  VocabularyWord w,
) async {
  final l10n = context.l10n;
  final target = ankiTarget(ref.read(bookReaderOptionsProvider));
  if (isIOS) return addToAnkiMobile(w, target, l10n);
  final done = await sendToAnkiConnect([w], target, l10n);
  if (done.sent > 0) {
    botToast(done.updated > 0 ? l10n.anki_updated : l10n.anki_added, second: 2);
  }
}

Future<void> exportForAnki(WidgetRef ref, List<VocabularyWord> words) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/tabiyomi-vocabulary.txt');
  await file.writeAsString(
    ankiExport(words, ankiTarget(ref.read(bookReaderOptionsProvider))),
  );
  await shareOrCopy(
    ShareParams(files: [XFile(file.path, mimeType: 'text/plain')]),
  );
}

/// As far as still here: a local book's folder may be renamed, and the files of
/// one book may each have a chapter by the same url.
(Manga?, Chapter?) whereFound(VocabularyWord w) {
  final link = w.link ?? '';
  final Manga? manga;
  if (w.source == 'local') {
    final books = mangaRepository.getLocalByItemType(ItemType.novel);
    final now = matchLocalTitle(link, [for (final b in books) b.link ?? '']);
    manga = books.where((b) => now != null && b.link == now).firstOrNull;
  } else {
    manga = link.isEmpty
        ? null
        : mangaRepository.findByLinkAndItemType(link, ItemType.novel);
  }
  final chapter = chapterRepository
      .getAllByMangaId(manga?.id)
      .where(
        (c) =>
            (c.url ?? '') == (w.chapterUrl ?? '') &&
            mayBeOneFile(c.archivePath ?? '', w.archivePath ?? ''),
      )
      .firstOrNull;
  return (manga, chapter);
}

/// The book's page where the chapter is gone.
Future<void> goToPlace(BuildContext context, VocabularyWord w) async {
  final (manga, chapter) = whereFound(w);
  if (manga == null) {
    botToast(context.l10n.vocabulary_book_gone, second: 3);
    return;
  }
  if (chapter == null) {
    await context.push('/manga-reader/detail', extra: manga.id);
    return;
  }
  if (w.cfi case final cfi? when cfi.isNotEmpty) {
    pendingBookPlace = (chapterId: chapter.id!, cfi: cfi);
  }
  try {
    await chapter.pushToReaderView(context, ignoreIsRead: true);
  } finally {
    // Consumed by the reader this opened, or by none, never by a later one.
    pendingBookPlace = null;
  }
}

bool get canSpeakSaved => NovelTtsService.instance.isSupported || isIOS;

/// As the lookup card says it.
void speakSaved(
  BuildContext context,
  WidgetRef ref,
  VocabularyWord w, {
  bool Function()? wanted,
}) {
  final o = ref.read(bookReaderOptionsProvider);
  unawaited(
    sayWord(
      w.word,
      w.lang,
      us: o.accent == 'us',
      entries: [WordLookup(w.word, w.lang, o).best.then((a) => a?.entry)],
      wanted: () => context.mounted && (wanted?.call() ?? true),
    ),
  );
}
