import 'package:bot_toast/bot_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:shiori/shiori.dart';

Future<void> updateLibrary({
  required WidgetRef ref,
  required BuildContext context,
  required List<Manga> mangaList,
  required ItemType itemType,
  bool wholeLibrary = false,
}) async {
  // A local title has nothing to fetch.
  mangaList = [
    for (final m in mangaList)
      if (!(m.isLocalArchive ?? false)) m,
  ];
  final itemtype = itemType.name[0].toUpperCase() + itemType.name.substring(1);
  AppLogger.log("Starting $itemtype library update...");
  if (mangaList.isEmpty) {
    AppLogger.log("$itemtype library is empty. Nothing to update.");
    return;
  }
  final notifier = ref.read(libraryUpdateProvider.notifier);
  // A second run does not start; say so, and offer to stop the first, which
  // may be the scheduled one with no progress of its own.
  if (ref.read(libraryUpdateProvider).running) {
    botToast(
      context.l10n.library_update_running,
      second: 5,
      actions: [ShioriToastAction(context.l10n.cancel, notifier.requestCancel)],
    );
    return;
  }
  notifier.begin();
  // Cancel stops the run after the current entry, along with the failures
  // dialog, even if pressed while the last count is still shown. Each
  // progress toast replaces the previous one, so pressing it leaves none.
  var cancelPressed = false;
  final cancel = [
    ShioriToastAction(context.l10n.cancel, () {
      cancelPressed = true;
      notifier.requestCancel();
    }),
  ];
  var dismissToast = botToast(
    context.l10n.updating_library("0", "0", "0"),
    fontSize: 13, // shiori: compact toast typography for library update HUD
    // Shown until the next count replaces it, along with Cancel, however long
    // a title takes.
    second: 3600,
    alignY: !context.isTablet ? 0.85 : 1,
    actions: cancel,
  );
  final LibraryUpdateResult result;
  // An exception used to leave the run marked as running, blocking later
  // updates.
  try {
    result = await notifier.runUpdate(
      mangaList: mangaList,
      itemtype: itemtype,
      wholeLibrary: wholeLibrary,
      onProgress: (done, failed, total) {
        if (!context.mounted ||
            ref.read(libraryUpdateProvider).cancelRequested) {
          return;
        }
        final previous = dismissToast;
        dismissToast = botToast(
          context.l10n.updating_library(done, failed, total),
          fontSize:
              13, // shiori: compact toast typography for library update HUD
          second: 3600,
          alignY: !context.isTablet ? 0.85 : 1,
          animationDuration: 0,
          dismissDirections: [DismissDirection.none],
          onlyOne: false,
          actions: cancel,
        );
        previous();
      },
    );
  } catch (_) {
    dismissToast();
    rethrow;
  } finally {
    notifier.end();
  }
  final failures = result.failures;
  final failed = failures.length;
  if (result.queued > 0) {
    ref.invalidate(processDownloadsProvider());
    ref.read(processDownloadsProvider());
  }
  // Keep the last count up for a moment; a cancelled run shows none.
  if (!result.cancelled) await Future.delayed(const Duration(seconds: 1));
  BotToast.cleanAll();
  // Persist this run's failures so they can be reviewed and migrated away
  // later from the Updates tab's error screen, in addition to the dialog
  // below, which a cancelled run skips.
  ref.read(updateErrorsProvider.notifier).merge(result.attempted, failures);
  if (context.mounted &&
      failures.isNotEmpty &&
      !result.cancelled &&
      !cancelPressed) {
    // Show the failures in a dismissible dialog rather than a transient toast,
    // so the list can be reviewed at the user's pace and isn't missed when many
    // entries fail. See #623.
    final retry = await showDialog<bool>(
      context: context,
      builder: (context) => ShioriDialog(
        title: context.l10n.update_failed_count(failed),
        content: SizedBox(
          width: context.width(0.8),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: context.height(0.5)),
            // ListView.builder so rows are built lazily - a large library with
            // many failed updates won't build one widget per entry up front.
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: failures.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(failures[index].name),
                    Text(
                      failures[index].error,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.shiori.text.meta.copyWith(
                        color: context.shiori.color.fgMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        actions: [
          ShioriButton.quiet(
            label: context.l10n.retry_failed,
            onPressed: () => Navigator.pop(context, true),
          ),
          ShioriButton(
            label: context.l10n.ok,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
    if (retry == true && context.mounted) {
      final ids = {for (final f in failures) f.mangaId};
      await updateLibrary(
        ref: ref,
        context: context,
        mangaList: mangaList.where((m) => ids.contains(m.id)).toList(),
        itemType: itemType,
      );
    }
  }
}
