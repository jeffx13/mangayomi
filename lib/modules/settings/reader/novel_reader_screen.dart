import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_settings.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/book_reader/book_speech.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/tts_settings_tab.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_reader_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/toast.dart';

/// What a novel's page looks like, in whichever reader this device opens.
class NovelPageSettings extends StatelessWidget {
  const NovelPageSettings({super.key});

  @override
  Widget build(BuildContext context) =>
      hasWebView ? const BookOptions() : const ReaderSettingsTab();
}

class NovelReadAloudSettings extends ConsumerWidget {
  const NovelReadAloudSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      ShioriSettingRow(
        icon: Symbols.record_voice_over_rounded,
        title: context.l10n.book_voice,
        subtitle: context.l10n.settings_voice_per_language,
        arrow: true,
        onTap: () => _pickVoice(context, ref),
      ),
      ShioriSettingRow(
        icon: Symbols.format_quote_rounded,
        title: context.l10n.tts_dialogue_voice,
        subtitle: context.l10n.tts_dialogue_voice_info,
        arrow: true,
        onTap: () => _pickVoice(context, ref, dialogue: true),
      ),
      const TtsSettingsTab(),
    ],
  );

  /// Voices are chosen for a language, which no open book names here.
  Future<void> _pickVoice(
    BuildContext context,
    WidgetRef ref, {
    bool dialogue = false,
  }) async {
    var languages = const <String>[];
    try {
      languages = [
        for (final l in await NovelTtsService.instance.getLanguages()) '$l',
      ]..sort();
    } catch (e) {
      debugPrint('voice languages: $e');
    }
    if (!context.mounted) return;
    if (languages.isEmpty) {
      botToast(context.l10n.tts_fail_no_voice);
      return;
    }
    final byVoices = <String, String>{};
    for (final language in languages) {
      byVoices.putIfAbsent(voiceKey(language), () => language);
    }
    final current = voiceKey(
      ref.read(ttsLanguageStateProvider) ??
          Localizations.localeOf(context).toLanguageTag(),
    );
    final picked = await showShioriChoice<String>(
      context,
      title: context.l10n.tts_language,
      searchHint: context.l10n.search,
      noMatchesLabel: context.l10n.no_result,
      selected: byVoices[current],
      options: [
        for (final language in byVoices.values)
          ShioriChoice(language, languageLabel(language)),
      ],
    );
    if (picked != null && context.mounted) {
      showVoicePicker(context, picked, dialogue: dialogue);
    }
  }
}

class NovelLookUpSettings extends StatelessWidget {
  const NovelLookUpSettings({super.key});

  @override
  Widget build(BuildContext context) =>
      const Column(children: [LookupSettings(), AnkiSettings(headed: true)]);
}
