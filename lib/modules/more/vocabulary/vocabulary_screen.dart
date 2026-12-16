import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart'
    show languageName;
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_view.dart'
    show pendingBookPlace;
import 'package:mangayomi/modules/lookup/dictionary.dart' show findWord;
import 'package:mangayomi/modules/lookup/wiktionary.dart' show baseLanguage;
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/share.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shiori/shiori.dart';

final vocabularyProvider = StreamProvider<List<VocabularyWord>>(
  (ref) => vocabularyRepository.watchAll(),
);

/// The reader's Anki settings, with empty fields set to their defaults.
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

/// Sends [w] to Anki: through AnkiMobile on iOS, AnkiConnect elsewhere.
Future<void> addToAnki(
  BuildContext context,
  WidgetRef ref,
  VocabularyWord w,
) async {
  final l10n = context.l10n;
  final target = ankiTarget(ref.read(bookReaderOptionsProvider));
  if (Platform.isIOS) {
    final opened = await launchUrl(
      ankiMobileLink(w, target),
      mode: LaunchMode.externalApplication,
    ).catchError((Object _) => false);
    if (!opened) botToast(l10n.anki_mobile_missing, second: 4);
    return;
  }
  try {
    await addThroughAnkiConnect(w, target);
    botToast(l10n.anki_added, second: 2);
  } on AnkiUnreachable {
    botToast(l10n.anki_connect_missing, second: 5);
  } on AnkiRefused catch (e) {
    botToast(l10n.anki_failed(e.message), second: 5);
  }
}

/// Shares [words] as a file Anki can import.
Future<void> exportForAnki(WidgetRef ref, List<VocabularyWord> words) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/mangayomi-vocabulary.txt');
  await file.writeAsString(
    ankiExport(words, ankiTarget(ref.read(bookReaderOptionsProvider))),
  );
  await shareOrCopy(
    ShareParams(files: [XFile(file.path, mimeType: 'text/plain')]),
  );
}

/// The book [w] was found in and its chapter, as far as they are still here.
/// A local book may be in a folder of another name by now, and the files of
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

/// Opens the reader where [w] was found, or its book's page when the chapter
/// is gone.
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

/// The words saved from books' Define cards, to search, filter by book and
/// language, and send to Anki.
class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key});

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> {
  String _query = '';
  final _search = TextEditingController();

  /// Deleted words the snackbar can still bring back: hidden now, deleted
  /// once it closes, so sync only ever sees a word go.
  final _leaving = <int>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String? _book;
  String? _lang;
  final _selected = <int>{};

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final words = [
      for (final w
          in ref.watch(vocabularyProvider).value ?? const <VocabularyWord>[])
        if (!_leaving.contains(w.id)) w,
    ];
    final books = {
      for (final w in words)
        if (w.bookTitle.isNotEmpty) w.bookTitle,
    }.toList()..sort();
    final langs = {
      for (final w in words)
        if (w.lang.isNotEmpty) baseLanguage(w.lang),
    }.toList()..sort();
    // A filter whose words were all deleted has no chip left to clear it.
    if (books.length < 2 || !books.contains(_book)) _book = null;
    if (langs.length < 2 || !langs.contains(_lang)) _lang = null;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final w in words)
        if ((_book == null || w.bookTitle == _book) &&
            (_lang == null || baseLanguage(w.lang) == _lang) &&
            vocabularyWordMatches(w, query))
          w,
    ];
    final selected = [
      for (final w in shown)
        if (_selected.contains(w.id)) w,
    ];
    final selecting = selected.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        leading: selecting
            ? IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Symbols.close_rounded),
                onPressed: () => setState(_selected.clear),
              )
            : null,
        title: Text(
          selecting ? l10n.n_selected(selected.length) : l10n.vocabulary,
        ),
        actions: selecting
            ? [
                IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .selectAllButtonLabel,
                  icon: const Icon(Symbols.select_all_rounded),
                  onPressed: () =>
                      setState(() => _selected.addAll(shown.map((w) => w.id!))),
                ),
                IconButton(
                  tooltip: l10n.anki_export,
                  icon: const Icon(Symbols.ios_share_rounded),
                  onPressed: () => exportForAnki(ref, selected),
                ),
                IconButton(
                  tooltip: l10n.delete,
                  icon: const Icon(Symbols.delete_rounded),
                  onPressed: () => _delete(selected),
                ),
              ]
            : [
                if (shown.isNotEmpty)
                  IconButton(
                    tooltip: l10n.anki_export,
                    icon: const Icon(Symbols.ios_share_rounded),
                    onPressed: () => exportForAnki(ref, shown),
                  ),
                IconButton(
                  tooltip: l10n.anki_settings,
                  icon: const Icon(Symbols.tune_rounded),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    constraints: const BoxConstraints(maxWidth: 640),
                    builder: (context) =>
                        const SingleChildScrollView(child: AnkiSettings()),
                  ),
                ),
              ],
      ),
      body: words.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.vocabulary_empty, textAlign: TextAlign.center),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Symbols.search_rounded),
                      hintText: l10n.search,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
                if (books.length > 1 || langs.length > 1)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Row(
                      children: [
                        if (books.length > 1)
                          _filter(_book ?? l10n.vocabulary_all_books, {
                            null: l10n.vocabulary_all_books,
                            for (final b in books) b: b,
                          }, (v) => setState(() => _book = v)),
                        if (langs.length > 1)
                          _filter(
                            _lang == null
                                ? l10n.book_lookup_all
                                : languageName(_lang!),
                            {
                              null: l10n.book_lookup_all,
                              for (final l in langs) l: languageName(l),
                            },
                            (v) => setState(() => _lang = v),
                          ),
                      ],
                    ),
                  ),
                Expanded(
                  child: shown.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n.vocabulary_no_match),
                              TextButton(
                                onPressed: () => setState(() {
                                  _search.clear();
                                  _query = '';
                                  _book = null;
                                  _lang = null;
                                }),
                                child: Text(l10n.clear_filters),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: shown.length,
                          itemBuilder: (context, i) =>
                              _tile(shown[i], selecting),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _filter(
    String label,
    Map<String?, String> options,
    void Function(String?) onSelected,
  ) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: PopupMenuButton<String?>(
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final MapEntry(:key, :value) in options.entries)
          PopupMenuItem(value: key, child: Text(value)),
      ],
      child: Chip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            const Icon(Symbols.arrow_drop_down_rounded, size: 18),
          ],
        ),
      ),
    ),
  );

  Widget _tile(VocabularyWord w, bool selecting) {
    final scheme = Theme.of(context).colorScheme;
    final picked = _selected.contains(w.id);
    void toggle() =>
        setState(() => picked ? _selected.remove(w.id) : _selected.add(w.id!));
    return ListTile(
      selected: picked,
      leading: selecting
          ? Icon(
              picked ? Symbols.check_circle_rounded : Symbols.circle_rounded,
              fill: picked ? 1 : 0,
            )
          : null,
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: w.word),
            if (w.reading case final r? when r.isNotEmpty)
              TextSpan(
                text: '  $r',
                style: context.shiori.text.meta.copyWith(color: scheme.primary),
              ),
          ],
        ),
      ),
      subtitle: Text(
        [
          w.meaning.split('\n').first,
          if (_book == null && w.bookTitle.isNotEmpty) w.bookTitle,
        ].where((x) => x.isNotEmpty).join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: selecting ? toggle : () => _open(w),
      onLongPress: toggle,
    );
  }

  Future<void> _delete(List<VocabularyWord> words) async {
    final l10n = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.vocabulary_delete_words(words.length)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes != true) return;
    await vocabularyRepository.delete(words);
    if (mounted) setState(_selected.clear);
  }

  void _open(VocabularyWord w) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheet) {
        final theme = Theme.of(sheet);
        final at = findWord(w.sentence, w.word);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            16 + MediaQuery.paddingOf(sheet).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(w.word, style: theme.textTheme.headlineSmall),
              if (w.reading case final r? when r.isNotEmpty)
                Text(r, style: TextStyle(color: theme.colorScheme.primary)),
              if (w.base case final b? when b.isNotEmpty)
                Text('→ $b', style: theme.textTheme.bodySmall),
              const SizedBox(height: 12),
              if (w.meaning.isNotEmpty) Text(w.meaning),
              if (w.sentence.isNotEmpty && w.sentence != w.word) ...[
                const SizedBox(height: 12),
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    children: switch (at) {
                      null => [TextSpan(text: w.sentence)],
                      (final from, final to) => [
                        TextSpan(text: w.sentence.substring(0, from)),
                        TextSpan(
                          text: w.sentence.substring(from, to),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(text: w.sentence.substring(to)),
                      ],
                    },
                  ),
                ),
              ],
              if (w.bookTitle.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(w.bookTitle, style: theme.textTheme.bodySmall),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // AnkiDroid supports neither AnkiMobile's links nor
                  // AnkiConnect, so Android only gets the export.
                  if (!Platform.isAndroid)
                    FilledButton.tonalIcon(
                      icon: const Icon(Symbols.style_rounded),
                      label: Text(l10n.anki_add),
                      onPressed: () => addToAnki(sheet, ref, w),
                    ),
                  if (w.link != null)
                    OutlinedButton.icon(
                      icon: const Icon(Symbols.menu_book_rounded),
                      label: Text(l10n.vocabulary_go_to_place),
                      onPressed: () {
                        Navigator.pop(sheet);
                        goToPlace(context, w);
                      },
                    ),
                  TextButton.icon(
                    icon: const Icon(Symbols.delete_rounded),
                    label: Text(l10n.delete),
                    onPressed: () {
                      Navigator.pop(sheet);
                      final id = w.id!;
                      setState(() => _leaving.add(id));
                      final messenger = ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar();
                      // Not persist: the word goes once this closes.
                      final shown = messenger.showSnackBar(
                        SnackBar(
                          persist: false,
                          content: Text(l10n.vocabulary_deleted),
                          action: SnackBarAction(
                            label: l10n.undo,
                            onPressed: () {},
                          ),
                        ),
                      );
                      unawaited(
                        shown.closed.then((why) async {
                          if (why != SnackBarClosedReason.action) {
                            await vocabularyRepository.delete([w]);
                          }
                          if (mounted) setState(() => _leaving.remove(id));
                        }),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The deck, note type and fields for new cards, and the AnkiMobile profile
/// on iOS. Shown in Vocabulary and in Settings.
class AnkiSettings extends ConsumerWidget {
  const AnkiSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final notifier = ref.read(bookReaderOptionsProvider.notifier);
    final l10n = context.l10n;
    Widget field(
      String label,
      String value,
      void Function(BookReaderOptions o, String v) set,
    ) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: TextFormField(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          border: const OutlineInputBorder(),
        ),
        onChanged: (v) => notifier.set((x) => set(x, v.trim())),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text(
            l10n.anki_settings,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        field(l10n.anki_deck, o.ankiDeck, (x, v) => x.ankiDeck = v),
        field(
          l10n.anki_note_type,
          o.ankiNoteType,
          (x, v) => x.ankiNoteType = v,
        ),
        field(l10n.anki_front_field, o.ankiFront, (x, v) => x.ankiFront = v),
        field(l10n.anki_back_field, o.ankiBack, (x, v) => x.ankiBack = v),
        if (Platform.isIOS)
          field(l10n.anki_profile, o.ankiProfile, (x, v) => x.ankiProfile = v),
        SizedBox(
          height:
              16 +
              MediaQuery.viewInsetsOf(context).bottom +
              MediaQuery.paddingOf(context).bottom,
        ),
      ],
    );
  }
}
