import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_general_settings_tab.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_reader_settings_sheet.dart';
import 'package:mangayomi/modules/read_aloud/tts_settings_tab.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showNovelSettings(
  BuildContext context, {
  required NovelReaderController readerController,
  required ValueNotifier<ReaderMode> readerMode,
  required PageMode pageMode,
  required ValueChanged<ReaderMode> onReaderModeChanged,
  required ValueChanged<PageMode> onPageModeChanged,
  required ValueNotifier<bool> autoScroll,
  required ValueNotifier<bool> autoScrollPage,
  required ValueNotifier<double> pageOffset,
}) => showTabbedSheet(
  context,
  of: SheetOf.novelReader,
  tabs: [
    Tab(text: context.l10n.reader),
    Tab(text: context.l10n.general),
    if (readAloudAvailable) Tab(text: context.l10n.book_read_aloud),
  ],
  children: [
    ReaderSettingsTab(
      readerController: readerController,
      currentReaderMode: readerMode.value,
      onReaderModeChanged: onReaderModeChanged,
      currentPageMode: pageMode,
      onPageModeChanged: onPageModeChanged,
    ),
    GeneralSettingsTab(
      autoScrollPage: autoScrollPage,
      autoScroll: autoScroll,
      readerController: readerController,
      pageOffset: pageOffset,
      readerMode: readerMode,
    ),
    if (readAloudAvailable) const TtsSettingsTab(),
  ],
);
