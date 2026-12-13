import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/modules/manga/detail/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Imports a book or volume opened in Mangayomi from Files into the books
/// folder and the library, then opens it where it was left. Shows progress
/// as it arrives, and why when it can't.
Future<void> openFiles(WidgetRef ref, List<OpenedFile> files) async {
  // On a cold start the files can arrive before the first frame, which a
  // toast needs.
  await WidgetsBinding.instance.endOfFrame;
  // Report failures together at the end: each toast replaces the previous.
  final failures = <(Object, StackTrace?)>[];
  final messages = <String>[];
  void failed(String name, String reason, Object error, [StackTrace? s]) {
    failures.add((error, s));
    messages.add(
      localizedMessage((l10n) => l10n.book_open_failed(name, reason)),
    );
  }

  final paths = <String>[];
  for (final file in files) {
    final path = file.path;
    if (path == null) {
      failed(file.name, file.error ?? '', '${file.name}: ${file.error}');
    } else {
      paths.add(path);
    }
  }
  ImportResult? result;
  void Function() hideAdding = () {};
  if (paths.isNotEmpty) {
    hideAdding = botToast(
      localizedMessage(
        (l10n) => l10n.adding_book(files.map((f) => f.name).join(', ')),
      ),
    );
    try {
      final series = await askVolumes(paths);
      result = await ref.read(
        openedFilesProvider(paths, series: series).future,
      );
    } catch (e, stack) {
      failed(
        files.map((f) => f.name).join(', '),
        errorToastMessage(e),
        e,
        stack,
      );
    }
  }
  final manga = result?.titles.firstOrNull;
  final told = result?.message != null;
  if (failures.isEmpty) {
    hideAdding();
    if (result != null) reportImport(result);
  } else {
    for (final (error, stack) in failures.skip(1)) {
      recordError(error, stack: stack, source: 'open in');
    }
    final (error, stack) = failures.first;
    toastError(
      error,
      stack: stack,
      source: 'open in',
      message: messages.join('\n'),
    );
  }
  if (manga == null) return;
  final context = navigatorKey.currentContext;
  // Not during first-run setup: the book stays in the library.
  if (context == null || !context.mounted) {
    if (failures.isEmpty && !told) {
      botToast(localizedMessage((l10n) => l10n.added_to_library));
    }
    return;
  }
  final chapter =
      resumeTargetFor(manga, incognito: ref.read(incognitoModeStateProvider)) ??
      manga.getChapterListForReading().firstOrNull;
  if (chapter == null) {
    if (failures.isEmpty && !told) botToast(context.l10n.added_to_library);
    return;
  }
  chapter.manga.value ??= manga;
  await pushMangaReaderView(context: context, chapter: chapter);
}
