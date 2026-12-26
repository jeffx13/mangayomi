import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/title/widgets/tracking_menu.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

Future<void> showTrackerCardMenu(
  BuildContext context, {
  required TrackerSync sync,
  required TrackerLinks links,

  /// Asked again at the tap: the row may change while the menu is open.
  required Track Function() track,
  required int syncId,
  required ItemType itemType,
  required int mangaId,

  /// Inside a list of one tracker's entries there is no other match to pick.
  required bool inOwnList,
  required int? unlinkedSeason,

  /// The title's episode the entry begins at, and what changes it.
  ({int episode, VoidCallback pick})? begins,

  /// One of a show's seasons: stopping takes all of them along.
  bool allSeasons = false,
}) async {
  final url = track().trackingUrl ?? '';
  final tracker = trackInfos(syncId).$2;
  final isLocal = syncId == TrackerProviders.local.syncId;
  final act = await showShioriSheet<VoidCallback>(
    context,
    title: tracker,
    builder: (sheet) {
      final l10n = sheet.l10n;
      Widget row(
        IconData icon,
        String title,
        VoidCallback act, {
        String? subtitle,
        bool destructive = false,
      }) => ShioriSettingRow(
        icon: icon,
        title: title,
        subtitle: subtitle,
        destructive: destructive,
        onTap: () => Navigator.pop(sheet, act),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (url.isNotEmpty)
            row(
              Symbols.open_in_new_rounded,
              l10n.tracker_open_on(tracker),
              () => ExternalBrowser.open(url),
            ),
          if (!inOwnList && !isLocal)
            row(Symbols.swap_horiz_rounded, l10n.track_change_match, () {
              final manga = mangaRepository.findById(mangaId);
              if (manga != null) {
                pickEntry(context, manga, syncId, current: track());
              }
            }),
          if (unlinkedSeason case final season?)
            row(
              Symbols.add_link_rounded,
              l10n.tracker_link_season(season),
              () => links.linkSeason(mangaId, season, [syncId]),
            ),
          if (begins != null)
            row(
              Symbols.first_page_rounded,
              l10n.tracker_begins_at(begins.episode),
              begins.pick,
            ),
          const Divider(),
          row(
            Symbols.link_off_rounded,
            l10n.track_remove,
            () => _undoable(
              allSeasons
                  ? _stopAll(sync, syncId, mangaId)
                  : sync.stopTracking(track()),
              (l10n) => l10n.tracker_stopped(tracker),
            ),
            subtitle: isLocal
                ? l10n.track_remove_local_msg
                : l10n.tracker_stop_info,
          ),
          if (!isLocal &&
              track().onList &&
              (TrackerProviders.of(syncId)?.canRemove ?? true))
            row(
              Symbols.delete_rounded,
              l10n.tracker_remove_from_list,
              () => _undoable(
                sync.removeFromList(track(), itemType),
                (l10n) => l10n.tracker_removed(tracker),
              ),
              subtitle: l10n.tracker_remove_info,
              destructive: true,
            ),
        ],
      );
    },
  );
  if (context.mounted) act?.call();
}

void Function() _stopAll(TrackerSync sync, int syncId, int mangaId) {
  final undos = [
    for (final row in trackRepository.getBySyncIdAndMangaId(syncId, mangaId))
      sync.stopTracking(row),
  ];
  return () {
    for (final undo in undos) {
      undo();
    }
  };
}

void _undoable(
  void Function() undo,
  String Function(AppLocalizations) message,
) => botToast(
  localizedMessage(message),
  tone: ShioriToastTone.success,
  actions: [ShioriToastAction(localizedMessage((l10n) => l10n.undo), undo)],
);
