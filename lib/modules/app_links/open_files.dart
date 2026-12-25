import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Takes books, comics and audiobooks the user picks into the library, as
/// opening them from Files does.
Future<void> pickAndOpenFiles(BuildContext context, WidgetRef ref) async {
  final picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: const [
      'cbz',
      'zip',
      ...bookExtensions,
      ...audioExtensions,
    ],
    linuxOptions: const LinuxOptions(lockParentWindow: true),
  );
  if (picked.isEmpty || !context.mounted) return;
  await openFiles(ref, [
    for (final file in picked) (name: file.name, path: file.path, error: null),
  ], dialogContext: context);
}

/// Imports a book or volume from Files and opens it where it was left;
/// questions are asked over [dialogContext] where no page is up.
Future<void> openFiles(
  WidgetRef ref,
  List<OpenedFile> files, {
  BuildContext? dialogContext,
}) async {
  // The page that asked may be gone by the time they are in.
  final container = ProviderScope.containerOf(ref.context, listen: false);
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
      final series = await askVolumes(
        paths,
        context: dialogContext?.mounted == true ? dialogContext : null,
      );
      result = await container.read(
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
  if (!await openImported(container, manga) && failures.isEmpty && !told) {
    botToast(localizedMessage((l10n) => l10n.added_to_library));
  }
}

/// Opens [manga], just imported, where it was left; false at once when it
/// can't be, as during first-run setup.
Future<bool> openImported(ProviderContainer container, Manga manga) async {
  final context = navigatorKey.currentContext;
  if (context == null || !context.mounted) return false;
  final chapter =
      resumeTargetFor(
        manga,
        incognito: container.read(incognitoModeStateProvider),
      ) ??
      manga.getChapterListForReading().firstOrNull;
  if (chapter == null) return false;
  chapter.manga.value ??= manga;
  await pushMangaReaderView(context: context, chapter: chapter);
  return true;
}
