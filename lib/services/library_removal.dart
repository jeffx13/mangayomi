import 'package:mangayomi/l10n/generated/app_localizations.dart';

import 'dart:async';

import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';

/// What was read stays. An imported title's files go once Undo is past.
Future<void> removeTitles(
  List<Manga> titles, {
  bool fromLibrary = true,
  List<Chapter> downloads = const [],
}) async {
  if (titles.isEmpty) return;
  final ids = [for (final title in titles) title.id!];
  final imports = [
    if (fromLibrary)
      for (final title in titles)
        if (title.isImported) title.id!,
  ];
  final removedAt = fromLibrary
      ? await mangaRepository.setInLibrary(ids, false)
      : null;

  final finished = {
    ...downloadRepository.getDownloadedIdsAmong([
      for (final chapter in downloads) chapter.id!,
    ]),
  };
  // Stopped for good: only a finished download can be brought back.
  for (final chapter in downloads) {
    if (!finished.contains(chapter.id)) await chapter.deleteDownloadedFiles();
  }
  final removal = await DownloadRemoval.begin([
    for (final chapter in downloads)
      if (finished.contains(chapter.id)) chapter,
  ]);

  String said(AppLocalizations l10n) => switch (ids.length) {
    _ when !fromLibrary => l10n.n_downloads_deleted(downloads.length),
    _ when imports.isNotEmpty => l10n.removed_with_imported_files,
    1 => l10n.removed_from_library,
    final count => l10n.titles_removed(count),
  };
  void putBack() {
    unawaited(removal.undo());
    if (fromLibrary) unawaited(mangaRepository.setInLibrary(ids, true));
  }

  // Nothing is deleted later, so Undo works for as long as it is there.
  if (imports.isEmpty && finished.isEmpty) {
    botToast(
      localizedMessage(said),
      tone: ShioriToastTone.success,
      actions: [
        if (fromLibrary)
          ShioriToastAction(localizedMessage((l10n) => l10n.undo), putBack),
      ],
    );
    return;
  }
  toastWithUndo(
    localizedMessage(said),
    act: () {
      unawaited(removal.commit());
      unawaited(_forget(imports, removedAt));
    },
    undo: putBack,
  );
}

/// [settled] is told once deleted or brought back.
Future<void> deleteDownloadsWithUndo(
  List<Chapter> chapters, {
  void Function()? settled,
}) async {
  if (chapters.isEmpty) return;
  final removal = await DownloadRemoval.begin(chapters);
  void end(Future<void> done) => unawaited(done.then((_) => settled?.call()));
  toastWithUndo(
    localizedMessage((l10n) => l10n.n_downloads_deleted(removal.count)),
    act: () => end(removal.commit()),
    undo: () => end(removal.undo()),
  );
}

Future<void> _forget(List<int> imports, int? removedAt) async {
  for (final id in imports) {
    final title = mangaRepository.findById(id);
    // Changed since: put back, perhaps removed again with its own Undo.
    if (title == null ||
        title.favorite == true ||
        title.updatedAt != removedAt) {
      continue;
    }
    // While a copy can't go the title stays, for Clean database to find.
    if (await deleteKeptCopies(id)) await mangaRepository.wipeMangas([title]);
  }
}
