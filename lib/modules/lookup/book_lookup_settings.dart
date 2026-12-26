import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/lookup/lookup_texts.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/translator_sheet.dart';
import 'package:mangayomi/modules/settings/setting_segments.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// In the Aa panel and in Settings.
class LookupSettings extends ConsumerWidget {
  const LookupSettings({super.key, this.inSheet = false});

  /// Over a book, where Ask AI's settings open as a sheet.
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final o = ref.watch(bookReaderOptionsProvider);
    final l10n = context.l10n;
    void set(void Function(BookReaderOptions x) change) =>
        ref.read(bookReaderOptionsProvider.notifier).set(change);
    Widget row(String title, String value, VoidCallback onTap) =>
        ShioriSettingRow(title: title, value: value, onTap: onTap);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: ownDictionaries,
          builder: (context, _) => ShioriSettingsGroup(
            title: l10n.book_dictionaries,
            footer: l10n.book_dictionaries_order_note,
            children: [
              for (final group in dictionaryGroups.keys)
                ShioriSettingRow(
                  title: dictionaryGroupName(context, group),
                  value: switch (dictionariesOn(o, group)) {
                    [] => l10n.off,
                    final on => [
                      for (final id in on) dictionaryLabel(context, id),
                    ].join(', '),
                  },
                  onTap: () => openDictionaries(context, group),
                ),
            ],
          ),
        ),
        ShioriSettingsGroup(
          title: l10n.book_lookup_translation,
          children: [
            row(
              l10n.book_translator,
              translatorLabel(context, o.translator, o),
              () => pickTranslator(context, ref),
            ),
            row(
              l10n.book_translate_into,
              o.translateTo.isEmpty
                  ? '${l10n.book_device_language} · '
                        '${languageName(deviceLanguage())}'
                  : languageName(translateTarget(o)),
              () => pickTranslateLanguage(context, ref),
            ),
            ShioriSettingRow(
              title: l10n.book_second_language,
              subtitle: l10n.book_second_language_for(
                languageName(translateTarget(o)),
              ),
              value: switch (secondTarget(o)) {
                final second? => languageName(second),
                null => null,
              },
              arrow: true,
              onTap: () => pickTranslateLanguage(context, ref, second: true),
            ),
          ],
        ),
        ShioriSettingsGroup(
          title: l10n.ask_ai,
          children: [AskRow(inSheet: inSheet)],
        ),
        ShioriSettingsGroup(
          title: l10n.book_lookup_card_settings,
          children: [
            SettingSegments<String>(
              title: l10n.book_pronunciation,
              value: o.accent,
              values: const {'uk': 'UK', 'us': 'US'},
              onChanged: (v) => set((x) => x.accent = v),
            ),
            ShioriSwitchRow(
              title: l10n.book_lookup_instant,
              value: o.instantLookup,
              onChanged: (v) => set((x) => x.instantLookup = v),
            ),
            SettingSegments<String>(
              title: l10n.book_lookup_edge,
              below: true,
              value: o.lookupEdge,
              values: {
                'auto': l10n.book_lookup_auto,
                'top': l10n.book_lookup_top,
                'bottom': l10n.book_lookup_bottom,
              },
              onChanged: (v) => set((x) => x.lookupEdge = v),
            ),
          ],
        ),
      ],
    );
  }
}
