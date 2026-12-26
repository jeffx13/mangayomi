import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a web chapter's page on its site, in the browser: the reader that asks
/// is the one without a web view.
Future<void> openChapterPage(BuildContext context, Chapter chapter) async {
  final manga = chapter.manga.value!;
  final source = getSource(
    manga.lang!,
    manga.source!,
    manga.sourceId,
    installedOnly: true,
  );
  if (source == null) {
    botToast(context.l10n.source_not_installed_named(manga.source ?? ''));
    return;
  }
  final base = (source.baseUrl ?? '').replaceFirst(RegExp(r'/+$'), '');
  final url = chapter.url!.startsWith('/')
      ? '$base${chapter.url!}'
      : chapter.url!;
  await ExternalBrowser.open(url);
}
