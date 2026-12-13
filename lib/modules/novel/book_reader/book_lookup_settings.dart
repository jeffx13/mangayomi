import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/modules/novel/book_reader/book_lookup_card.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/offline_dictionary.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

// The languages a lookup translates into, and its settings.

/// Languages to translate into, by their own names: on iOS those Apple
/// lists, elsewhere those Google supports. English, Chinese, Japanese and
/// Korean come first.
const translateLanguages = {
  'en': 'English',
  'zh-Hans': '简体中文',
  'zh-Hant': '繁體中文',
  'ja': '日本語',
  'ko': '한국어',
  'ar': 'العربية',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'it': 'Italiano',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'pt': 'Português',
  'ru': 'Русский',
  'th': 'ไทย',
  'tr': 'Türkçe',
  'uk': 'Українська',
  'vi': 'Tiếng Việt',
};

const _leading = ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko'];

/// The device's language, as a [translateLanguages] code.
String deviceLanguage() {
  final l = WidgetsBinding.instance.platformDispatcher.locale;
  if (l.languageCode != 'zh') return l.languageCode;
  final traditional =
      l.scriptCode == 'Hant' ||
      const {'TW', 'HK', 'MO'}.contains(l.countryCode);
  return traditional ? 'zh-Hant' : 'zh-Hans';
}

/// The target language: the one chosen, or else the device's.
String translateTarget(BookReaderOptions o) => switch (o.translateTo) {
  '' => deviceLanguage(),
  'zh' => 'zh-Hans', // as 0.9.108 kept it
  final code => code,
};

String languageName(String code) {
  final base = baseLanguage(code);
  return translateLanguages[code] ??
      translateLanguages[base] ??
      (base == 'zh' ? translateLanguages['zh-Hans']! : code);
}

/// Picks the language to translate into: languages on this iPhone first,
/// then recent ones, then all, with a search.
Future<void> pickTranslateLanguage(
  BuildContext context,
  WidgetRef ref, {
  String source = '',
}) async {
  final o = ref.read(bookReaderOptionsProvider);
  final code = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.6,
    ),
    builder: (_) => _LanguageSheet(
      current: translateTarget(o),
      recent: o.recentTranslateTo,
      languages: lookupChannel<List<Object?>>('languages', source),
    ),
  );
  if (code == null) return;
  ref
      .read(bookReaderOptionsProvider.notifier)
      .set(
        (x) => x
          ..translateTo = code
          ..recentTranslateTo = [
            code,
            ...x.recentTranslateTo.where((c) => c != code),
          ].take(4).toList(),
      );
}

typedef _Language = ({String code, String name, bool installed});

class _LanguageSheet extends StatefulWidget {
  const _LanguageSheet({
    required this.current,
    required this.recent,
    required this.languages,
  });
  final String current;
  final List<String> recent;

  /// Apple's languages on iOS, each `{code, name, installed}`.
  final Future<List<Object?>?> languages;

  @override
  State<_LanguageSheet> createState() => _LanguageSheetState();
}

class _LanguageSheetState extends State<_LanguageSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder<List<Object?>?>(
      future: widget.languages,
      builder: (context, apple) {
        final all = <_Language>[
          if (apple.data case final list? when list.isNotEmpty)
            for (final m in list.whereType<Map>())
              (
                code: '${m['code']}',
                name: '${m['name']}',
                installed: m['installed'] == true,
              )
          else
            for (final e in translateLanguages.entries)
              (code: e.key, name: e.value, installed: false),
        ];
        int rank(_Language l) {
          final i = _leading.indexOf(l.code);
          return i < 0 ? _leading.length : i;
        }

        all.sort(
          (a, b) => rank(a) != rank(b)
              ? rank(a).compareTo(rank(b))
              : a.name.compareTo(b.name),
        );
        final query = _query.trim().toLowerCase();
        Widget tile(_Language l) => ListTile(
          dense: true,
          title: Text(l.name),
          trailing: l.code == widget.current
              ? Icon(Icons.check, color: scheme.primary)
              : null,
          onTap: () => Navigator.pop(context, l.code),
        );
        Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            text,
            style: TextStyle(
              color: scheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
        final installed = all.where((l) => l.installed).toList();
        final recent = [
          for (final c in widget.recent)
            ?all.where((l) => l.code == c && !l.installed).firstOrNull,
        ];
        // Keep the search results above the keyboard.
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    isDense: true,
                    prefixIcon: const Icon(Icons.search),
                    hintText: l10n.book_lookup_search_languages,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView(
                  children: query.isNotEmpty
                      ? [
                          for (final l in all)
                            if (l.name.toLowerCase().contains(query) ||
                                l.code.toLowerCase().startsWith(query))
                              tile(l),
                        ]
                      : [
                          if (installed.isNotEmpty) ...[
                            heading(l10n.book_lookup_on_device),
                            ...installed.map(tile),
                          ],
                          if (recent.isNotEmpty) ...[
                            heading(l10n.book_lookup_recent),
                            ...recent.map(tile),
                          ],
                          heading(l10n.book_lookup_all),
                          ...all.map(tile),
                        ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Lookup settings, in the Aa panel and in Settings: whether Look up opens
/// the card or Apple's dictionary, the card's edge, the translation
/// language and, for Chinese, the offline dictionary.
class LookupSettings extends ConsumerWidget {
  const LookupSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Platform.isIOS)
          ListTile(
            dense: true,
            title: Text(l10n.book_define_opens),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: 'wiktionary',
                    label: Text(l10n.book_lookup_card_choice),
                  ),
                  ButtonSegment(
                    value: 'apple',
                    label: Text(l10n.book_ios_dictionary),
                  ),
                ],
                selected: {o.dictionary},
                onSelectionChanged: (s) => ref
                    .read(bookReaderOptionsProvider.notifier)
                    .set((x) => x.dictionary = s.first),
              ),
            ),
          ),
        SwitchListTile(
          dense: true,
          title: Text(l10n.book_lookup_instant),
          value: o.instantLookup,
          onChanged: (v) => ref
              .read(bookReaderOptionsProvider.notifier)
              .set((x) => x.instantLookup = v),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_lookup_edge),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: 'auto',
                  label: Text(l10n.book_lookup_auto),
                ),
                ButtonSegment(value: 'top', label: Text(l10n.book_lookup_top)),
                ButtonSegment(
                  value: 'bottom',
                  label: Text(l10n.book_lookup_bottom),
                ),
              ],
              selected: {o.lookupEdge},
              onSelectionChanged: (s) => ref
                  .read(bookReaderOptionsProvider.notifier)
                  .set((x) => x.lookupEdge = s.first),
            ),
          ),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_translate_into),
          trailing: Text(
            o.translateTo.isEmpty
                ? '${l10n.book_device_language} · ${languageName(deviceLanguage())}'
                : languageName(translateTarget(o)),
          ),
          onTap: () => pickTranslateLanguage(context, ref),
        ),
        if (baseLanguage(translateTarget(o)) == 'zh')
          const _OfflineDictionaryTile(),
      ],
    );
  }
}

/// Downloads or deletes the offline English-Chinese dictionary.
class _OfflineDictionaryTile extends StatefulWidget {
  const _OfflineDictionaryTile();

  @override
  State<_OfflineDictionaryTile> createState() => _OfflineDictionaryTileState();
}

class _OfflineDictionaryTileState extends State<_OfflineDictionaryTile> {
  static final _files = OfflineDictionaryFiles.instance;
  int? _size;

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
    final size = await _files.size();
    if (mounted) setState(() => _size = size);
  }

  Future<void> _download() async {
    try {
      await _files.download();
    } catch (_) {
      if (mounted) botToast(context.l10n.book_offline_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final size = _size;
    return ValueListenableBuilder<double?>(
      valueListenable: _files.progress,
      builder: (context, progress, _) => ListTile(
        dense: true,
        title: Text(l10n.book_offline_dictionary),
        subtitle: Text(switch ((progress, size)) {
          (final p?, _) => l10n.book_offline_downloading((p * 100).round()),
          (_, final s?) => l10n.book_offline_on_device(
            '${(s / 1e6).toStringAsFixed(1)} MB',
          ),
          _ => l10n.book_offline_about,
        }),
        trailing: switch ((progress, size)) {
          (final p?, _) => SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              value: p == 0 ? null : p,
              strokeWidth: 2.5,
            ),
          ),
          (_, _?) => TextButton(
            onPressed: _files.delete,
            child: Text(l10n.delete),
          ),
          _ => TextButton(
            onPressed: _download,
            child: Text(
              l10n.book_offline_download(OfflineDictionaryFiles.downloadSize),
            ),
          ),
        },
      ),
    );
  }
}
