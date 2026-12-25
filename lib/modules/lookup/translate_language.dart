import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const _leading = ['en', 'zh-Hans', 'zh-Hant', 'ja', 'ko'];

/// [l] as a [translateLanguages] code.
String languageCodeOf(Locale l) {
  if (l.languageCode != 'zh') return l.languageCode;
  final traditional =
      l.scriptCode == 'Hant' ||
      const {'TW', 'HK', 'MO'}.contains(l.countryCode);
  return traditional ? 'zh-Hant' : 'zh-Hans';
}

String deviceLanguage() =>
    languageCodeOf(WidgetsBinding.instance.platformDispatcher.locale);

/// The one chosen, or else the device's.
String translateTarget(BookReaderOptions o) =>
    o.translateTo.isEmpty ? deviceLanguage() : o.translateTo;

/// Where a text already in the first goes; null when that is the same one.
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

/// [second] picks the second one.
Future<void> pickTranslateLanguage(
  BuildContext context,
  WidgetRef ref, {
  String source = '',
  bool second = false,
}) async {
  final o = ref.read(bookReaderOptionsProvider);
  final code = await showShioriSheet<String>(
    context,
    title: second
        ? context.l10n.book_second_language
        : context.l10n.book_translate_into,
    maxHeightFactor: 0.6,
    useRootNavigator: false,
    scrollable: false,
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
        Widget tile(_Language l) => ShioriChoiceRow(
          title: l.name,
          selected: l.code == widget.current,
          onTap: () => Navigator.pop(context, l.code),
        );
        Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(
            ShioriSpace.s16,
            ShioriSpace.s16,
            ShioriSpace.s16,
            ShioriSpace.s4,
          ),
          child: ShioriGroupLabel(text, maxLines: 2),
        );
        final installed = all.where((l) => l.installed).toList();
        final recent = [
          for (final c in widget.recent)
            ?all.where((l) => l.code == c && !l.installed).firstOrNull,
        ];
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                0,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: ShioriSearchField(
                hint: l10n.book_lookup_search_languages,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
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
        );
      },
    );
  }
}
