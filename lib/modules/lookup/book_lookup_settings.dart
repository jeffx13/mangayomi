import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/extensions/others.dart';

// The languages a lookup translates into, and its settings.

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

/// Where a text already in the [translateTarget] goes: the language chosen
/// for it, or the device's; null when that is the same one.
String? secondTarget(BookReaderOptions o) {
  final second = o.translateSecond.isEmpty
      ? deviceLanguage()
      : o.translateSecond;
  return baseLanguage(second) == baseLanguage(translateTarget(o))
      ? null
      : second;
}

String languageName(String code) {
  final base = baseLanguage(code);
  return translateLanguages[code] ??
      translateLanguages[base] ??
      (base == 'zh' ? translateLanguages['zh-Hans']! : code);
}

/// Picks the language to translate into, or the [second] one: languages on
/// this iPhone first, then recent ones, then all, with a search.
Future<void> pickTranslateLanguage(
  BuildContext context,
  WidgetRef ref, {
  String source = '',
  bool second = false,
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
      current: second ? secondTarget(o) : translateTarget(o),
      recent: o.recentTranslateTo,
      languages: lookupChannel<List<Object?>>('languages', source),
    ),
  );
  if (code == null) return;
  ref.read(bookReaderOptionsProvider.notifier).set((x) {
    second ? x.translateSecond = code : x.translateTo = code;
    x.recentTranslateTo = [
      code,
      ...x.recentTranslateTo.where((c) => c != code),
    ].take(4).toList();
  });
}

typedef _Language = ({String code, String name, bool installed});

class _LanguageSheet extends StatefulWidget {
  const _LanguageSheet({
    required this.current,
    required this.recent,
    required this.languages,
  });
  final String? current;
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
          selected: l.code == widget.current,
          trailing: l.code == widget.current
              ? Icon(Symbols.check_rounded, color: scheme.primary)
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
                    prefixIcon: const Icon(Symbols.search_rounded),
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

/// A dictionary's name, as the card and Settings show it; [short] is the
/// card footer's, where room is tight.
String dictionaryLabel(BuildContext context, String id, {bool short = false}) =>
    switch (id) {
      'youdao' => 'Youdao',
      'bing' => 'Bing',
      'cambridge-zh' =>
        short
            ? context.l10n.book_dictionary_cambridge_zh_short
            : context.l10n.book_dictionary_cambridge_zh,
      'offline' || 'cedict' => context.l10n.book_offline_dictionary,
      'cambridge' => 'Cambridge',
      'oxford' => "Oxford Learner's",
      'longman' => 'Longman',
      'google' => 'Google',
      'vocabulary' => 'Vocabulary.com',
      'apple' => context.l10n.book_ios_dictionary,
      'guifan' => short ? '规范词典' : '现代汉语规范词典',
      'moedict' => '國語辭典',
      'hanying' => '汉英大辞典',
      'baike' => '百度百科',
      'wiktionary' => 'Wiktionary',
      _ => id,
    };

String _dictionaryAbout(BuildContext context, String id) {
  final l10n = context.l10n;
  return switch (id) {
    'youdao' => l10n.book_dictionary_about_youdao,
    'bing' => l10n.book_dictionary_about_bing,
    'cambridge-zh' => l10n.book_dictionary_about_cambridge_zh,
    'offline' => l10n.book_dictionary_about_offline,
    'cambridge' => l10n.book_dictionary_about_cambridge,
    'oxford' => l10n.book_dictionary_about_oxford,
    'longman' => l10n.book_dictionary_about_longman,
    'google' => l10n.book_dictionary_about_google,
    'vocabulary' => l10n.book_dictionary_about_vocabulary,
    'apple' => l10n.book_dictionary_about_apple,
    'guifan' => l10n.book_dictionary_about_guifan,
    'moedict' => l10n.book_dictionary_about_moedict,
    'hanying' => l10n.book_dictionary_about_hanying,
    'cedict' => l10n.book_dictionary_about_cedict,
    'baike' => l10n.book_dictionary_about_baike,
    'wiktionary' => l10n.book_dictionary_about_wiktionary,
    _ => '',
  };
}

/// A translator's name; an AI model's is the model's.
String translatorLabel(BuildContext context, String id, BookReaderOptions o) =>
    switch (id) {
      'google' => 'Google Translate',
      'apple' => context.l10n.book_translator_apple,
      'deepl' => 'DeepL',
      'azure' => 'Microsoft Translator',
      'ai' =>
        o.aiModel.trim().isEmpty
            ? context.l10n.book_translator_ai
            : o.aiModel.trim(),
      _ => id,
    };

String _translatorAbout(BuildContext context, String id) {
  final l10n = context.l10n;
  return switch (id) {
    'google' => l10n.book_translator_about_google,
    'apple' => l10n.book_translator_about_apple,
    'deepl' => l10n.book_translator_about_deepl,
    'azure' => l10n.book_translator_about_azure,
    'ai' => l10n.book_translator_about_ai,
    _ => '',
  };
}

Future<void> _sheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxWidth: 640,
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      builder: (_) => child,
    );

/// Picks the dictionary for English words or for [chinese] ones, which the
/// card uses from then on.
Future<void> pickDictionary(
  BuildContext context,
  WidgetRef ref, {
  bool chinese = false,
}) => _sheet(context, _DictionarySheet(chinese: chinese));

/// Picks the translator, with the key a keyed one needs.
Future<void> pickTranslator(BuildContext context, WidgetRef ref) async {
  await LookupKeys.load();
  if (context.mounted) await _sheet(context, const _TranslatorSheet());
}

Widget _heading(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
  child: Text(
    text,
    style: TextStyle(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.w600,
    ),
  ),
);

/// A choice in a picker: its name, what it is, a check when chosen.
Widget _choice(
  BuildContext context, {
  required String title,
  required String about,
  required bool selected,
  required VoidCallback onTap,
  Widget? trailing,
}) => ListTile(
  title: Text(title),
  subtitle: about.isEmpty ? null : Text(about),
  selected: selected,
  trailing:
      trailing ??
      (selected
          ? Icon(
              Symbols.check_rounded,
              color: Theme.of(context).colorScheme.primary,
            )
          : null),
  onTap: onTap,
);

class _DictionarySheet extends ConsumerWidget {
  const _DictionarySheet({required this.chinese});
  final bool chinese;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    final chosen = chinese ? o.dictionaryZh : o.dictionary;
    void pick(String id) {
      ref
          .read(bookReaderOptionsProvider.notifier)
          .set((x) => chinese ? x.dictionaryZh = id : x.dictionary = id);
      Navigator.pop(context);
    }

    Widget item(String id) => _choice(
      context,
      title: dictionaryLabel(context, id),
      about: _dictionaryAbout(context, id),
      selected: chosen == id,
      onTap: () => pick(id),
      trailing: switch (id) {
        'offline' => _OfflineDictionaryTile(
          files: OfflineDictionaryFiles.english,
          selected: chosen == id,
        ),
        'cedict' => _OfflineDictionaryTile(
          files: OfflineDictionaryFiles.chinese,
          selected: chosen == id,
        ),
        _ => null,
      },
    );

    return ListView(
      shrinkWrap: true,
      children: [
        if (chinese) ...[
          _heading(context, l10n.book_dictionary_zh),
          for (final id in chineseDictionaries)
            if (availableHere(id)) item(id),
        ] else ...[
          _heading(context, l10n.book_dictionaries_bilingual),
          for (final id in bilingualDictionaries)
            if (availableHere(id)) item(id),
          _heading(context, l10n.book_dictionaries_english),
          for (final id in englishDictionaries)
            if (availableHere(id)) item(id),
        ],
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Text(
            chinese
                ? l10n.book_dictionaries_note_zh
                : l10n.book_dictionaries_note,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _TranslatorSheet extends ConsumerWidget {
  const _TranslatorSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    void pick(String id) => ref
        .read(bookReaderOptionsProvider.notifier)
        .set((x) => x.translator = id);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final id in translators)
            if (availableHere(id)) ...[
              _choice(
                context,
                title: translatorLabel(context, id, o),
                about: _translatorAbout(context, id),
                selected: o.translator == id,
                onTap: () {
                  pick(id);
                  // A keyed one stays open for its key.
                  if (translatorReady(id, o) ||
                      id == 'google' ||
                      id == 'apple') {
                    Navigator.pop(context);
                  }
                },
              ),
              if (o.translator == id) ?_keyFields(context, ref, id, o),
            ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget? _keyFields(
    BuildContext context,
    WidgetRef ref,
    String id,
    BookReaderOptions o,
  ) {
    final l10n = context.l10n;
    // Kept apart from `ref`: a field commits as the sheet closes.
    final options = ref.read(bookReaderOptionsProvider.notifier);
    void option(void Function(BookReaderOptions x) change) =>
        options.set(change);
    final fields = switch (id) {
      'deepl' => [
        _KeyField(
          label: l10n.book_translator_key,
          initial: LookupKeys.get(LookupKeys.deepl),
          secret: true,
          onChanged: (v) => _storeKey(l10n, LookupKeys.deepl, v),
        ),
      ],
      'azure' => [
        _KeyField(
          label: l10n.book_translator_key,
          initial: LookupKeys.get(LookupKeys.azure),
          secret: true,
          onChanged: (v) => _storeKey(l10n, LookupKeys.azure, v),
        ),
        _KeyField(
          label: l10n.book_translator_region,
          hint: 'eastasia',
          initial: o.azureRegion,
          onChanged: (v) => option((x) => x.azureRegion = v.trim()),
        ),
      ],
      'ai' => [
        _KeyField(
          label: l10n.book_translator_url,
          hint: 'https://api.openai.com/v1',
          initial: o.aiUrl,
          onChanged: (v) => option((x) => x.aiUrl = v.trim()),
        ),
        _KeyField(
          label: l10n.book_translator_model,
          initial: o.aiModel,
          onChanged: (v) => option((x) => x.aiModel = v.trim()),
        ),
        _KeyField(
          label: l10n.book_translator_key,
          initial: LookupKeys.get(LookupKeys.ai),
          secret: true,
          onChanged: (v) => _storeKey(l10n, LookupKeys.ai, v),
        ),
      ],
      _ => null,
    };
    if (fields == null) return null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...fields,
          Text(
            l10n.book_translator_keys_stay,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A key or address for a translator, saved when the field is left or the
/// sheet closes: every save restarts the open card's lookup.
Future<void> _storeKey(AppLocalizations l10n, String key, String v) async {
  if (!await LookupKeys.set(key, v)) botToast(l10n.book_translator_key_failed);
}

class _KeyField extends StatefulWidget {
  const _KeyField({
    required this.label,
    required this.initial,
    required this.onChanged,
    this.hint,
    this.secret = false,
  });
  final String label;
  final String initial;
  final String? hint;
  final bool secret;
  final ValueChanged<String> onChanged;

  @override
  State<_KeyField> createState() => _KeyFieldState();
}

class _KeyFieldState extends State<_KeyField> {
  late final _field = TextEditingController(text: widget.initial);
  late final _focus = FocusNode()..addListener(_onFocus);
  late bool _hidden = widget.secret;
  late String _saved = widget.initial;

  void _commit() {
    if (_field.text == _saved) return;
    _saved = _field.text;
    widget.onChanged(_saved);
  }

  void _onFocus() {
    if (!_focus.hasFocus) _commit();
  }

  @override
  void dispose() {
    _commit();
    _focus.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      controller: _field,
      focusNode: _focus,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      onSubmitted: (_) => _commit(),
      decoration: InputDecoration(
        isDense: true,
        labelText: widget.label,
        hintText: widget.hint,
        border: const OutlineInputBorder(),
        suffixIcon: widget.secret
            ? IconButton(
                tooltip: _hidden
                    ? context.l10n.book_translator_show_key
                    : context.l10n.book_translator_hide_key,
                icon: Icon(
                  _hidden
                      ? Symbols.visibility_rounded
                      : Symbols.visibility_off_rounded,
                  fill: 1,
                ),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
      ),
    ),
  );
}

/// Lookup settings, in the Aa panel and in Settings: the dictionary and
/// the translator, the language to translate into, the pronunciation, and
/// how the card opens.
class LookupSettings extends ConsumerWidget {
  const LookupSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    void set(void Function(BookReaderOptions x) change) =>
        ref.read(bookReaderOptionsProvider.notifier).set(change);
    Widget value(String text) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 180),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.end,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          dense: true,
          title: Text(l10n.book_dictionary_en),
          trailing: value(dictionaryLabel(context, o.dictionary)),
          onTap: () => pickDictionary(context, ref),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_dictionary_zh),
          trailing: value(dictionaryLabel(context, o.dictionaryZh)),
          onTap: () => pickDictionary(context, ref, chinese: true),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_translator),
          trailing: value(translatorLabel(context, o.translator, o)),
          onTap: () => pickTranslator(context, ref),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_translate_into),
          trailing: value(
            o.translateTo.isEmpty
                ? '${l10n.book_device_language} · ${languageName(deviceLanguage())}'
                : languageName(translateTarget(o)),
          ),
          onTap: () => pickTranslateLanguage(context, ref),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_second_language),
          subtitle: Text(
            l10n.book_second_language_for(languageName(translateTarget(o))),
          ),
          trailing: value(switch (secondTarget(o)) {
            final second? => languageName(second),
            null => '—',
          }),
          onTap: () => pickTranslateLanguage(context, ref, second: true),
        ),
        ListTile(
          dense: true,
          title: Text(l10n.book_pronunciation),
          trailing: SegmentedButton<String>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: 'uk', label: Text('UK')),
              ButtonSegment(value: 'us', label: Text('US')),
            ],
            selected: {o.accent},
            onSelectionChanged: (s) => set((x) => x.accent = s.first),
          ),
        ),
        SwitchListTile(
          dense: true,
          title: Text(l10n.book_lookup_instant),
          value: o.instantLookup,
          onChanged: (v) => set((x) => x.instantLookup = v),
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
              onSelectionChanged: (s) => set((x) => x.lookupEdge = s.first),
            ),
          ),
        ),
      ],
    );
  }
}

/// Downloads or deletes the offline English-Chinese dictionary, at the end
/// of its row in the dictionary picker.
class _OfflineDictionaryTile extends StatefulWidget {
  const _OfflineDictionaryTile({required this.files, required this.selected});
  final OfflineDictionaryFiles files;
  final bool selected;

  @override
  State<_OfflineDictionaryTile> createState() => _OfflineDictionaryTileState();
}

class _OfflineDictionaryTileState extends State<_OfflineDictionaryTile> {
  OfflineDictionaryFiles get _files => widget.files;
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
    final size = await _files.size().then<int?>(
      (s) => s,
      onError: (Object _) => null,
    );
    if (mounted) setState(() => _size = size);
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
    final size = _size;
    return ValueListenableBuilder<double?>(
      valueListenable: _files.progress,
      builder: (context, progress, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          switch ((progress, size)) {
            (final p?, _) => Tooltip(
              message: l10n.book_offline_downloading((p * 100).round()),
              child: SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  value: p == 0 ? null : p,
                  strokeWidth: 2.5,
                ),
              ),
            ),
            (_, final s?) => TextButton(
              onPressed: _delete,
              child: Text('${l10n.delete} · ${s.formattedFileSize()}'),
            ),
            _ => TextButton(
              onPressed: _download,
              child: Text(
                l10n.book_offline_download(
                  _files.downloadBytes.formattedFileSize(),
                ),
              ),
            ),
          },
          if (widget.selected)
            Icon(
              Symbols.check_rounded,
              color: Theme.of(context).colorScheme.primary,
            ),
        ],
      ),
    );
  }
}
