import 'package:mangayomi/utils/toast.dart';

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/say_word.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_media.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_send.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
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

/// Empty fields get their defaults; a word's language may name its own deck.
AnkiTargets ankiTargets(BookReaderOptions o) {
  final d = BookReaderOptions();
  String or(String v, String fallback) => v.isEmpty ? fallback : v;
  return (w) => (
    deck:
        o.ankiDecks[dictionaryGroup(w.lang, w.word)] ??
        or(o.ankiDeck, d.ankiDeck),
    noteType: or(o.ankiNoteType, d.ankiNoteType),
    front: or(o.ankiFront, d.ankiFront),
    back: or(o.ankiBack, d.ankiBack),
    profile: o.ankiProfile,
  );
}

/// AnkiMobile on iOS, AnkiConnect elsewhere. [picture] is what was seen
/// where the word was found.
Future<void> addToAnki(
  BuildContext context,
  WidgetRef ref,
  VocabularyWord w, {
  Future<Uint8List?> Function()? picture,
}) => sendCard(
  w,
  ref.read(bookReaderOptionsProvider),
  context.l10n,
  picture: picture,
);

/// [addToAnki] for who may be gone before the card is made.
Future<void> sendCard(
  VocabularyWord w,
  BookReaderOptions o,
  AppLocalizations l10n, {
  Future<Uint8List?> Function()? picture,
}) async {
  final target = ankiTargets(o);
  Future<AnkiMedia> media(VocabularyWord w) =>
      ankiMedia(w, o, picture: picture);
  if (isIOS) return addToAnkiMobile(w, target, l10n, media: media);
  final done = await sendToAnkiConnect([w], target, l10n, media: media);
  if (done.sent > 0) {
    botToast(done.updated > 0 ? l10n.anki_updated : l10n.anki_added, second: 2);
  }
}

Future<void> exportForAnki(WidgetRef ref, List<VocabularyWord> words) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/tabiyomi-vocabulary.txt');
  await file.writeAsString(
    ankiExport(words, ankiTargets(ref.read(bookReaderOptionsProvider))),
  );
  await shareOrCopy(
    ShareParams(files: [XFile(file.path, mimeType: 'text/plain')]),
  );
}

Manga? _titleOf(VocabularyWord w, ItemType kind) {
  final link = w.link ?? '';
  if (w.source == 'local') {
    final titles = mangaRepository.getLocalByItemType(kind);
    final now = matchLocalTitle(link, [for (final t in titles) t.link ?? '']);
    return titles.where((t) => now != null && t.link == now).firstOrNull;
  }
  if (link.isEmpty) return null;
  // Sources share links, and so do the languages of one.
  Manga? ofSource(String? lang) =>
      mangaRepository.findBySourceLinkAndItemType(w.source, lang, link, kind);
  return ofSource(w.lang) ??
      ofSource(w.lang.split('-').first) ??
      ofSource(null) ??
      mangaRepository.findByLinkAndItemType(link, kind);
}

/// As far as still here: a local book's folder may be renamed, and the files of
/// one book may each have a chapter by the same url.
(Manga?, Chapter?) whereFound(VocabularyWord w) {
  final kind = kindOfPlace(w.cfi);
  // An audiobook has times as a video does.
  final manga =
      _titleOf(w, kind) ??
      (kind == ItemType.anime ? _titleOf(w, ItemType.novel) : null);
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

/// The title's page where the chapter is gone.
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
  if (w.cfi case final place? when place.isNotEmpty) {
    pendingPlace = (chapterId: chapter.id!, place: place);
  }
  try {
    await chapter.pushToReaderView(context, ignoreIsRead: true);
  } finally {
    // Consumed by the reader this opened, or by none, never by a later one.
    pendingPlace = null;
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
