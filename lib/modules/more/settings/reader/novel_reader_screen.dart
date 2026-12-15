import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/tts/tts_settings_tab.dart';
import 'package:mangayomi/modules/novel/widgets/novel_general_settings_tab.dart';
import 'package:mangayomi/modules/novel/widgets/novel_reader_settings_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/http/m_client.dart' show hasWebView;
import 'package:mangayomi/utils/platform_utils.dart';

class NovelReaderScreen extends ConsumerWidget {
  const NovelReaderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ttsSupported = NovelTtsService.instance.isSupported;
    return DefaultTabController(
      length: ttsSupported ? 4 : 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.novel_reader),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(text: context.l10n.reader),
              Tab(text: context.l10n.general),
              if (ttsSupported) Tab(text: context.l10n.book_read_aloud),
              Tab(text: context.l10n.book_lookup),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            if (hasWebView)
              const BookOptions()
            else
              SingleChildScrollView(
                padding: pageInsets(context),
                child: const ReaderSettingsTab(),
              ),
            SingleChildScrollView(
              padding: pageInsets(context),
              child: const GeneralSettingsTab(),
            ),
            if (ttsSupported)
              SingleChildScrollView(
                padding: pageInsets(context),
                child: const TtsSettingsTab(),
              ),
            SingleChildScrollView(
              padding: pageInsets(context),
              child: const Column(
                children: [LookupSettings(), Divider(), AnkiSettings()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
