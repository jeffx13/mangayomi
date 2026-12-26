import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/sync_progress_provider.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart'
    show localScanProvider;
import 'package:mangayomi/services/sync/storage/book_files.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart' show FileFormatter;
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

/// [problem], as [BookFilesState] names it, in words.
String bookProblemText(AppLocalizations l10n, String problem) =>
    problem == BookFilesState.away
    ? l10n.storage_away
    : storageProblemText(l10n, problem);

/// What the Books too row says of the books in the storage.
String booksSummary(AppLocalizations l10n, BookFilesState books) {
  if (books.problem case final problem?) return bookProblemText(l10n, problem);
  if (books.waiting) return l10n.waiting_for_wifi;
  if (books.lying.isEmpty) return l10n.books_too_summary;
  return l10n.books_in_storage(
    books.lying.length,
    books.size.formattedFileSize(),
  );
}

/// After a title's files are deleted here: whether the storage keeps them.
Future<void> offerStorageRemoval(
  BuildContext context,
  WidgetRef ref,
  String name,
  List<String> paths,
) async {
  if (paths.isEmpty || !context.mounted) return;
  final l10n = context.l10n;
  final books = ref.read(bookFilesProvider.notifier);
  final remove = await showShioriConfirm(
    context,
    title: l10n.books_keep_title,
    message: l10n.books_keep_message(name),
    confirmLabel: l10n.books_remove,
    cancelLabel: l10n.books_keep,
    destructive: true,
  );
  if (!remove) return;
  // Not waited for: a sync that runs goes first, and the page is leaving.
  unawaited(
    books.remove(paths).catchError((Object error, StackTrace stack) {
      toastError(
        error,
        stack: stack,
        source: 'sync',
        message: bookProblemText(l10n, BookFiles.problemOf(error)),
      );
    }),
  );
}

/// The books the storage has: fetched here one by one or all, or taken out.
class StorageBooksScreen extends ConsumerStatefulWidget {
  const StorageBooksScreen({super.key});

  @override
  ConsumerState<StorageBooksScreen> createState() => _StorageBooksState();
}

class _StorageBooksState extends ConsumerState<StorageBooksScreen> {
  /// Which of the books being fetched is under way, and how much of it.
  ({int at, int of, double? part})? _fetching;
  Completer<void>? _callOff;
  var _looking = true;
  String? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  @override
  void dispose() {
    final callOff = _callOff;
    if (callOff != null && !callOff.isCompleted) callOff.complete();
    super.dispose();
  }

  Future<void> _look() async {
    setState(() {
      _looking = true;
      _problem = null;
    });
    try {
      await ref.read(bookFilesProvider.notifier).look();
    } catch (error, stack) {
      if (error is! SyncHostUnreachable && error is! StorageRefused) {
        recordError(error, stack: stack, source: 'sync');
      }
      _problem = BookFiles.problemOf(error);
    }
    if (mounted) setState(() => _looking = false);
  }

  Future<void> _fetch(List<StoredBook> books) async {
    final l10n = context.l10n;
    final files = ref.read(bookFilesProvider.notifier);
    final scan = ref.read(localScanProvider);
    final callOff = _callOff = Completer<void>();
    var fetched = 0;
    try {
      for (final (index, book) in books.indexed) {
        if (!mounted || callOff.isCompleted) break;
        setState(() => _fetching = (at: index + 1, of: books.length, part: 0));
        await files.fetch(
          book,
          scan: false,
          cancel: callOff.future,
          onProgress: (got, total) {
            final part = got / (total ?? book.size).clamp(1, 1 << 62);
            final now = _fetching;
            if (!mounted || now == null) return;
            if (part - (now.part ?? 0) < 0.01 && part < 1) return;
            setState(() => _fetching = (at: now.at, of: now.of, part: part));
          },
        );
        fetched++;
      }
    } on StorageCancelled {
      // What is whole stays.
    } catch (error, stack) {
      toastError(
        error,
        stack: stack,
        source: 'sync',
        message: bookProblemText(l10n, BookFiles.problemOf(error)),
      );
    }
    if (fetched > 0) await scan();
    if (mounted) setState(() => _fetching = null);
  }

  Future<void> _remove(StoredBook book) async {
    final l10n = context.l10n;
    final files = ref.read(bookFilesProvider.notifier);
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.books_remove,
      message: '${p.posix.basename(book.path)}\n${l10n.books_remove_message}',
      confirmLabel: l10n.remove,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await files.remove([book.path]);
    } catch (error, stack) {
      toastError(
        error,
        stack: stack,
        source: 'sync',
        message: bookProblemText(l10n, BookFiles.problemOf(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final books = ref.watch(storedBooksProvider);
    final found = books.asData?.value ?? const <StoredBook>[];
    final away = [
      for (final book in found)
        if (book.away) book,
    ];
    final syncing = ref.watch(syncProgressProvider(syncId: 1)).active;
    return Scaffold(
      appBar: AppBar(title: WholeText(l10n.books_title)),
      body: found.isEmpty
          ? _looking || books.isLoading
                ? const ShioriLoading()
                : _problem != null
                ? ErrorState(
                    message: bookProblemText(l10n, _problem!),
                    onRetry: _look,
                  )
                : ShioriEmptyState(
                    mood: ShioriMood.smiling,
                    title: l10n.books_none,
                    actionLabel: l10n.refresh,
                    onAction: _look,
                  )
          : ListView(
              padding: pageInsets(context),
              children: [
                if (_problem case final problem?)
                  _Line(
                    bookProblemText(l10n, problem),
                    color: context.shiori.color.error.foreground,
                  ),
                _Line(
                  l10n.books_count(
                    found.length,
                    found.fold(0, (sum, b) => sum + b.size).formattedFileSize(),
                  ),
                  color: context.shiori.color.fgMuted,
                ),
                if (_fetching case final fetching?)
                  _Fetching(
                    label: l10n.books_fetching(fetching.at, fetching.of),
                    part: fetching.part,
                    onCancel: () {
                      if (!_callOff!.isCompleted) _callOff!.complete();
                    },
                  )
                else if (away.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ShioriSpace.s16,
                      vertical: ShioriSpace.s8,
                    ),
                    child: ShioriButton(
                      label: l10n.books_fetch_all(away.length),
                      icon: Symbols.download_rounded,
                      expand: true,
                      onPressed: () => _fetch(away),
                    ),
                  ),
                for (final book in found)
                  _row(context, book, busy: syncing || _fetching != null),
              ],
            ),
    );
  }

  Widget _row(BuildContext context, StoredBook book, {required bool busy}) {
    final l10n = context.l10n;
    final title = book.book?.title;
    return ShioriSettingRow(
      icon: book.away
          ? Symbols.cloud_rounded
          : book.book == null
          ? Symbols.help_rounded
          : Symbols.menu_book_rounded,
      title: p.posix.basenameWithoutExtension(book.path),
      subtitle: [
        p.posix.extension(book.path).replaceFirst('.', '').toUpperCase(),
        book.size.formattedFileSize(),
        if (title == null) l10n.books_not_in_library else title,
      ].join(' · '),
      enabled: !busy,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (book.away)
            IconButton(
              tooltip: l10n.books_fetch,
              icon: const Icon(Symbols.download_rounded),
              onPressed: busy ? null : () => _fetch([book]),
            ),
          IconButton(
            tooltip: l10n.books_remove,
            icon: const Icon(Symbols.delete_rounded),
            onPressed: busy ? null : () => _remove(book),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ShioriSpace.s16,
      ShioriSpace.s8,
      ShioriSpace.s16,
      0,
    ),
    child: Text(text, style: context.shiori.text.meta.copyWith(color: color)),
  );
}

class _Fetching extends StatelessWidget {
  const _Fetching({
    required this.label,
    required this.part,
    required this.onCancel,
  });

  final String label;
  final double? part;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ShioriSpace.s16,
      vertical: ShioriSpace.s8,
    ),
    child: Row(
      spacing: ShioriSpace.s12,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ShioriSpace.s8,
            children: [
              Text(label, style: context.shiori.caption),
              ShioriProgressBar(value: part),
            ],
          ),
        ),
        ShioriButton.quiet(label: context.l10n.cancel, onPressed: onCancel),
      ],
    ),
  );
}
