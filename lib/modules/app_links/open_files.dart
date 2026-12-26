import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/widgets/unified_restore.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
import 'package:mangayomi/services/opened_videos.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:path/path.dart' as p;

const _videoExtensions = [
  'mp4',
  'mkv',
  'webm',
  'm4v',
  'mov',
  'avi',
  'flv',
  'wmv',
  'mpeg',
];

/// Takes books, comics and audiobooks the user picks into the library, as
/// opening them from Files does, and plays the videos among them. With
/// [videosOnly] nothing else can be picked.
Future<void> pickAndOpenFiles(
  BuildContext context,
  WidgetRef ref, {
  bool videosOnly = false,
}) async {
  final extensions = [
    if (!videosOnly) ...[
      'cbz',
      'zip',
      ...bookExtensions,
      ...audioExtensions,
      ...backupExtensions,
      // Android knows no type for theirs: this lets such files be picked.
      if (isAndroid) 'bin',
    ],
    ..._videoExtensions,
  ];
  final List<OpenedFile> files;
  // The other pickers leave a file where it is, but Android's, which copies.
  if (isIOS || isAndroid && videosOnly) {
    files = await OpenedFiles.pick(extensions, inPlace: _videoExtensions);
  } else {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: extensions,
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    files = [
      for (final file in picked)
        (name: file.name, path: file.path, error: null, size: null),
    ];
  }
  if (files.isEmpty || !context.mounted) return;
  await openFiles(ref, files, dialogContext: context);
}

/// The videos and backups a desktop started the app with, as paths or `file:`
/// addresses.
List<OpenedFile> filesAmong(List<String> arguments) => [
  for (final argument in arguments)
    if (argument.startsWith('file:')
            ? Uri.parse(argument).toFilePath()
            : argument
        case final path
        when File(path).existsSync() &&
            (isVideoFile(path) || isBackupFile(path)))
      (
        name: p.basename(path),
        path: File(path).absolute.path,
        error: null,
        size: null,
      ),
];

/// Plays [videos] where they lie, the first one now.
Future<void> _playVideos(
  ProviderContainer container,
  List<OpenedFile> videos,
) async {
  final chapter = await keepOpenedVideos([
    for (final file in videos)
      (
        name: file.name,
        path: file.path!,
        size: file.size ?? await File(file.path!).length(),
      ),
  ]);
  final context = navigatorKey.currentContext;
  if (context == null || !context.mounted) return;
  await pushMangaReaderView(context: context, chapter: chapter);
}

/// A backup opened during the first run, which restores it and moves on.
final openedBackupProvider = StateProvider<String?>(() => null);

/// One at a time, so their questions never lie over each other.
Future<void> _restoring = Future.value();

/// Asks at once what the restore page asks of each of [paths], once the app is
/// unlocked; [beforeRestore] leaves a reader whose title it may replace.
Future<void> restoreOpenedBackups(
  WidgetRef ref,
  List<String> paths, {
  VoidCallback? beforeRestore,
}) {
  final container = ProviderScope.containerOf(ref.context, listen: false);
  return _restoring = _restoring.then((_) async {
    for (final path in paths) {
      await _unlocked(container);
      if (!container.read(onboardingCompletedStateProvider)) {
        container.read(openedBackupProvider.notifier).state = path;
        continue;
      }
      beforeRestore?.call();
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await restoreBackupFile(context, ref, path);
      await discardHandover(path);
    }
  });
}

Future<void> _unlocked(ProviderContainer container) async {
  if (!container.read(appLockedProvider)) return;
  final unlocked = Completer<void>();
  final lock = container.listen(appLockedProvider, (_, locked) {
    if (!locked && !unlocked.isCompleted) unlocked.complete();
  });
  await unlocked.future;
  lock.close();
}

/// Imports a book or volume from Files and opens it where it was left, and
/// restores a backup among them; questions are asked over [dialogContext] where
/// no page is up.
Future<void> openFiles(
  WidgetRef ref,
  List<OpenedFile> files, {
  BuildContext? dialogContext,
  VoidCallback? beforeRestore,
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
  final videos = <OpenedFile>[];
  final backups = <String>[];
  for (final file in files) {
    final path = file.path;
    if (path == null) {
      failed(file.name, file.error ?? '', '${file.name}: ${file.error}');
    } else if (isVideoFile(file.name)) {
      videos.add(file);
    } else if (isBackupFile(path)) {
      backups.add(path);
    } else {
      paths.add(path);
    }
  }
  if (backups.isNotEmpty) {
    await restoreOpenedBackups(ref, backups, beforeRestore: beforeRestore);
    if (paths.isEmpty && videos.isEmpty && failures.isEmpty) return;
  }
  ImportResult? result;
  void Function() hideAdding = () {};
  if (paths.isNotEmpty) {
    hideAdding = botToast(
      localizedMessage(
        (l10n) => l10n.adding_book(paths.map(p.basename).join(', ')),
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
  if (videos.isNotEmpty) {
    try {
      await _playVideos(container, videos);
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'open in');
    }
    return;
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
