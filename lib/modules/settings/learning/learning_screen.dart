import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_settings.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_settings.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/learning_provider.dart';
import 'package:mangayomi/utils/language.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// How many common words a reader may know already.
const hardWordLevels = [0, 3000, 5000, 7000, 10000, 15000];

/// All that helps to learn a language with videos, manga and books.
class LearningScreen extends ConsumerWidget {
  const LearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(learningProvider);
    final set = ref.read(learningProvider.notifier).set;
    final deviceReads = ref.watch(deviceReadsPicturesProvider).value ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.learning)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          ShioriSettingsGroup(
            title: l10n.learning_videos,
            children: const [VideoLearningRows()],
          ),
          ShioriSettingsGroup(
            title: l10n.manga,
            children: [
              ShioriSwitchRow(
                title: l10n.learning_hold_bubble,
                subtitle: deviceReads
                    ? l10n.learning_hold_bubble_info
                    : l10n.learning_hold_bubble_google,
                value: options.holdBubble,
                onChanged: (on) => set((o) => o.holdBubble = on),
              ),
              if (deviceReads)
                ShioriValueRow<PictureReader>(
                  title: l10n.learning_picture_reader,
                  description: l10n.learning_picture_reader_info,
                  value: ref.watch(pictureReaderProvider),
                  options: [
                    ShioriChoice(
                      PictureReader.device,
                      l10n.learning_this_device(deviceWord(context)),
                    ),
                    const ShioriChoice(PictureReader.google, 'Google Lens'),
                  ],
                  onChanged: (reader) => set((o) => o.pictureReader = reader),
                ),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.learning_books,
            children: [
              ShioriValueRow<int>(
                title: l10n.learning_hard_words,
                description: l10n.learning_hard_words_info,
                value: options.hardWords,
                options: [
                  for (final level in hardWordLevels)
                    ShioriChoice(
                      level,
                      level == 0
                          ? l10n.off
                          : l10n.learning_hard_words_beyond(level),
                    ),
                ],
                onChanged: (level) => set((o) => o.hardWords = level),
              ),
              ShioriSwitchRow(
                title: l10n.learning_story,
                subtitle: l10n.learning_story_info,
                value: options.askStory,
                onChanged: (on) => set((o) => o.askStory = on),
              ),
              if (options.askStory) const AskRow(inSheet: false),
            ],
          ),
          ShioriSettingsGroup(
            title: l10n.learning_words,
            children: [
              ShioriSettingRow(
                title: l10n.book_dictionaries,
                arrow: true,
                onTap: () => openDictionaries(context),
              ),
              ShioriSettingRow(
                title: l10n.book_lookup,
                arrow: true,
                onTap: () => _open(
                  context,
                  (l) => l.book_lookup,
                  const LookupSettings(),
                ),
              ),
              ShioriSettingRow(
                title: l10n.anki_settings,
                value: isIOS || isDesktop
                    ? ref.watch(
                            bookReaderOptionsProvider.select(
                              (o) => o.ankiButton,
                            ),
                          )
                          ? l10n.on
                          : l10n.off
                    : null,
                arrow: true,
                onTap: () => _open(
                  context,
                  (l) => l.anki_settings,
                  const AnkiSettings(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _open(
    BuildContext context,
    String Function(AppLocalizations l10n) title,
    Widget rows,
  ) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => Scaffold(
        appBar: AppBar(title: Text(title(context.l10n))),
        body: SingleChildScrollView(padding: pageInsets(context), child: rows),
      ),
    ),
  );
}

/// The part for videos, which the player's own settings hold too.
class VideoLearningRows extends ConsumerWidget {
  const VideoLearningRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = ref.watch(learningProvider);
    final set = ref.read(learningProvider.notifier).set;
    return Column(
      children: [
        ShioriSwitchRow(
          title: l10n.learning_tap_word,
          subtitle: l10n.learning_tap_word_info,
          value: options.tapSubtitle,
          onChanged: (on) => set((o) => o.tapSubtitle = on),
        ),
        ShioriSwitchRow(
          title: l10n.learning_line_buttons,
          subtitle: l10n.learning_line_buttons_info,
          value: options.lineButtons,
          onChanged: (on) => set((o) => o.lineButtons = on),
        ),
        ShioriSwitchRow(
          title: l10n.learning_hidden_line,
          subtitle: l10n.learning_hidden_line_info,
          value: options.hiddenLine,
          onChanged: (on) => set((o) => o.hiddenLine = on),
        ),
        ShioriValueRow<String?>(
          title: l10n.learning_second_subtitle,
          searchHint: l10n.search,
          noMatchesLabel: l10n.no_result,
          value: options.secondSubtitle,
          options: [
            ShioriChoice(null, l10n.off),
            for (final locale in AppLocalizations.supportedLocales)
              ShioriChoice(
                locale.toLanguageTag(),
                languageName(context, locale.toLanguageTag()),
              ),
          ],
          onChanged: (language) => set((o) => o.secondSubtitle = language),
        ),
        ShioriSwitchRow(
          title: l10n.learning_plain_subtitles,
          value: options.plainSubtitles,
          onChanged: (on) => set((o) => o.plainSubtitles = on),
        ),
      ],
    );
  }
}
