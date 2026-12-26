// The page of the dictionaries: each group of languages has its own.
import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_speech.dart'
    show showVoicePicker;
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/how_common.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/yomitan.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/modules/widgets/swipe_to_delete.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/reorder.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Over the page or the card that leads here, at [group]'s tab.
Future<void> openDictionaries(BuildContext context, [String group = 'en']) =>
    Navigator.of(context)
        .push(createRoute<void>(page: DictionariesScreen(group: group)));

class DictionariesScreen extends StatefulWidget {
  const DictionariesScreen({super.key, this.group = 'en'});

  /// A key of [dictionaryGroups], whose tab shows first.
  final String group;

  @override
  State<DictionariesScreen> createState() => _DictionariesScreenState();
}

class _DictionariesScreenState extends State<DictionariesScreen>
    with SingleTickerProviderStateMixin {
  static final _groups = dictionaryGroups.keys.toList();

  late final _tabs = TabController(
    length: _groups.length,
    initialIndex: _groups.indexOf(widget.group).clamp(0, _groups.length - 1),
    vsync: this,
  );

  @override
  void initState() {
    super.initState();
    unawaited(ownDictionaries.load());
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// Each language by its own name, which needs no translating.
  String _tab(BuildContext context, String group) => switch (group) {
    'en' => 'English',
    'zh' => '中文',
    'ja' => '日本語',
    _ => context.l10n.dictionary_other_languages,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.book_dictionaries),
      bottom: ShioriTabBar(
        controller: _tabs,
        tabs: [for (final g in _groups) Tab(text: _tab(context, g))],
      ),
    ),
    body: ListenableBuilder(
      listenable: ownDictionaries,
      builder: (context, _) => TabBarView(
        controller: _tabs,
        children: [
          for (final group in _groups) _Group(group, onAdd: () => _add(group)),
        ],
      ),
    ),
  );

  Future<void> _add(String tab) async {
    final l10n = context.l10n;
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['zip'],
      linuxOptions: const LinuxOptions(lockParentWindow: true),
    );
    final path = picked.firstOrNull?.path;
    if (path == null) return;
    try {
      final added = await ownDictionaries.add(
        path,
        tab: tab,
        job: DictionaryImport(),
      );
      if (added == null) return;
      botToast(
        l10n.dictionary_added(added.title),
        tone: ShioriToastTone.success,
      );
      // It stands with its own language, which may be another tab's.
      if (mounted) _tabs.animateTo(_groups.indexOf(added.group));
    } on YomitanRefused catch (e) {
      botToast(switch (e.fault) {
        YomitanFault.notZip => l10n.dictionary_not_zip,
        YomitanFault.noIndex => l10n.dictionary_no_index,
        YomitanFault.format => l10n.dictionary_format,
        YomitanFault.empty => l10n.dictionary_empty,
        YomitanFault.broken => l10n.dictionary_broken,
      }, second: 5);
    } on FileSystemException catch (e) {
      debugPrint('dictionary import: $e');
      botToast(l10n.dictionary_not_added, second: 4);
    }
  }
}

class _Group extends ConsumerWidget {
  const _Group(this.group, {required this.onAdd});

  final String group;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final ids = dictionaryList(o, group);
    return ReorderableListView.builder(
      key: PageStorageKey(group),
      padding: pageBottomInsets(context),
      buildDefaultDragHandles: false,
      footer: _Below(group, onAdd: onAdd),
      itemCount: ids.length,
      onReorderItem: (from, to) => options.set(
        (x) => x.dictionaryOrder = {
          ...x.dictionaryOrder,
          group: moveItem(ids, from, to),
        },
      ),
      itemBuilder: (context, i) => Material(
        key: ValueKey('$group:${ids[i]}'),
        type: MaterialType.transparency,
        child: _Row(group, ids[i], index: i),
      ),
    );
  }
}

/// One dictionary: its place, its switch and, where it is a file, that file.
class _Row extends ConsumerWidget {
  const _Row(this.group, this.id, {required this.index});

  final String group, id;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    final own = ownDictionaries.byId(id);
    final files = switch (id) {
      'offline' => OfflineDictionaryFiles.english,
      'cedict' => OfflineDictionaryFiles.chinese,
      _ => null,
    };
    final toggle = ShioriSwitchRow(
      title: dictionaryLabel(context, id),
      subtitle: own != null && !own.terms
          ? l10n.dictionary_own_ranks(own.bytes.formattedFileSize())
          : dictionaryAbout(context, id),
      value: dictionaryOn(o, group, id),
      onChanged: (on) => ref
          .read(bookReaderOptionsProvider.notifier)
          .set(
            (x) => x.dictionariesOff = [
              ...x.dictionariesOff.where((e) => e != '$group:$id'),
              if (!on) '$group:$id',
            ],
          ),
    );
    final row = Row(
      // Beside the name and its switch, not between them and the file's row.
      crossAxisAlignment: files == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        RowHandle(index),
        Expanded(
          child: files == null
              ? toggle
              : _Offline(files: files, toggle: toggle, id: id),
        ),
      ],
    );
    if (own == null) return row;
    return SwipeToDelete(
      onDelete: () => _remove(context, own),
      child: GestureDetector(
        onLongPress: () => _remove(context, own),
        onSecondaryTap: () => _remove(context, own),
        child: row,
      ),
    );
  }

  void _remove(BuildContext context, OwnDictionary d) {
    ownDictionaries.hide(d.id);
    toastWithUndo(
      context.l10n.dictionary_removed(d.title),
      act: () => unawaited(ownDictionaries.remove(d.id)),
      undo: () => ownDictionaries.putBack(d.id),
    );
  }
}

/// A dictionary to download: its switch once it is here.
class _Offline extends StatefulWidget {
  const _Offline({required this.files, required this.toggle, required this.id});

  final OfflineDictionaryFiles files;
  final Widget toggle;
  final String id;

  @override
  State<_Offline> createState() => _OfflineState();
}

class _OfflineState extends State<_Offline> {
  OfflineDictionaryFiles get _files => widget.files;
  int? _size;
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    _files.changed.addListener(_refresh);
    _refresh();
  }

  @override
  void dispose() {
    _files.changed.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _refresh() async {
    final size = await _files.size().then<int?>(
      (s) => s,
      onError: (Object _) => null,
    );
    if (mounted) {
      setState(() {
        _size = size;
        _asked = true;
      });
    }
  }

  Future<void> _download() async {
    try {
      await _files.download();
    } catch (e) {
      debugPrint('offline dictionary download: $e');
      if (mounted) botToast(context.l10n.book_offline_failed);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showShioriConfirm(
      context,
      title: l10n.book_offline_dictionary,
      message: l10n.book_offline_delete_msg(
        _files.downloadBytes.formattedFileSize(),
      ),
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await _files.delete();
    } on FileSystemException {
      if (mounted) botToast(l10n.book_offline_delete_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final size = _size;
    return ValueListenableBuilder<double?>(
      valueListenable: _files.progress,
      builder: (context, progress, _) {
        if (size == null || progress != null) {
          return ShioriSettingRow(
            title: dictionaryLabel(context, widget.id),
            subtitle: progress != null
                ? l10n.book_offline_downloading((progress * 100).round())
                : !_asked
                ? dictionaryAbout(context, widget.id)
                : l10n.book_offline_state_missing,
            value: progress == null && _asked
                ? _files.downloadBytes.formattedFileSize()
                : null,
            arrow: false,
            trailing: progress != null
                ? SizedBox.square(
                    dimension: tokens.scaled(20),
                    child: CircularProgressIndicator(
                      value: progress == 0 ? null : progress,
                      strokeWidth: 2,
                    ),
                  )
                : Icon(Symbols.download_rounded, color: tokens.color.accent),
            onTap: progress != null ? null : _download,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            widget.toggle,
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: ShioriSpace.s16,
              ),
              child: Wrap(
                spacing: ShioriSpace.s4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.book_lookup_on_device} · '
                    '${size.formattedFileSize()}',
                    style: tokens.caption,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: Size.square(tokens.density.minTarget),
                      padding: const EdgeInsets.symmetric(
                        horizontal: ShioriSpace.s8,
                      ),
                    ),
                    onPressed: _delete,
                    child: Text(l10n.delete),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Under the list: adding one, and what goes for the language.
class _Below extends ConsumerWidget {
  const _Below(this.group, {required this.onAdd});

  final String group;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final options = ref.read(bookReaderOptionsProvider.notifier);
    final l10n = context.l10n;
    final tokens = context.shiori;
    // Read aloud's language for the group; the others have none of their own.
    final language = switch (group) {
      'en' => o.accent == 'us' ? 'en-US' : 'en-GB',
      'zh' => 'zh-CN',
      'ja' => 'ja-JP',
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: ownDictionaries.importing,
          builder: (context, job, _) => job == null
              ? ShioriSettingRow(
                  icon: Symbols.add_rounded,
                  title: l10n.dictionary_add,
                  subtitle: l10n.dictionary_add_about,
                  onTap: onAdd,
                )
              : ValueListenableBuilder(
                  valueListenable: job.done,
                  builder: (context, done, _) => Column(
                    children: [
                      ShioriSettingRow(
                        icon: Symbols.add_rounded,
                        title: l10n.dictionary_adding((done * 100).round()),
                        trailing: IconButton(
                          tooltip: l10n.cancel,
                          icon: const Icon(Symbols.close_rounded),
                          onPressed: job.cancel,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ShioriSpace.s16,
                        ),
                        child: LinearProgressIndicator(
                          value: done == 0 ? null : done,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ShioriSpace.s16,
            ShioriSpace.s8,
            ShioriSpace.s16,
            ShioriSpace.s4,
          ),
          child: Text(
            l10n.book_dictionaries_order_note,
            style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
          ),
        ),
        const Divider(height: ShioriSpace.s24),
        if (language != null && NovelTtsService.instance.isSupported)
          ShioriSettingRow(
            title: l10n.book_voice,
            value: switch (o.voices[voiceKey(language)]) {
              null => l10n.tts_voice_automatic,
              final v => v['label'] ?? v['name'] ?? '',
            },
            onTap: () => showVoicePicker(context, language),
          ),
        // AnkiDroid takes neither AnkiMobile's links nor AnkiConnect, so its
        // deck goes into the exported file only.
        ShioriSettingRow(
          title: l10n.dictionary_anki_deck,
          value: o.ankiDecks[group] ?? o.ankiDeck,
          onTap: () async {
            final deck = await showShioriPrompt(
              context,
              title: l10n.dictionary_anki_deck,
              initialValue: o.ankiDecks[group] ?? '',
              hint: o.ankiDeck,
              allowEmpty: true,
              confirmLabel: l10n.ok,
            );
            if (deck == null) return;
            options.set(
              (x) => x.ankiDecks = {
                ...x.ankiDecks..remove(group),
                if (deck.trim().isNotEmpty) group: deck.trim(),
              },
            );
          },
        ),
        if (rankedGroups.contains(group))
          ShioriSwitchRow(
            title: l10n.dictionary_ranks,
            value: !o.ranksOff.contains(group),
            onChanged: (on) => options.set(
              (x) => x.ranksOff = [
                ...x.ranksOff.where((g) => g != group),
                if (!on) group,
              ],
            ),
          ),
        const SizedBox(height: ShioriSpace.s16),
      ],
    );
  }
}
