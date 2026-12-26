import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/downloads/providers/queue_next_downloads.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

List<String> downloadChoiceLabels(
  AppLocalizations l10n, {
  bool anime = false,
}) => [
  anime ? l10n.next_episode : l10n.next_chapter,
  anime ? l10n.next_5_episodes : l10n.next_5_chapters,
  anime ? l10n.next_10_episodes : l10n.next_10_chapters,
  anime ? l10n.next_25_episodes : l10n.next_25_chapters,
  anime ? l10n.unwatched : l10n.unread,
  anime ? l10n.all_episodes : l10n.all_chapters,
];

const nextDownloadCounts = [1, 5, 10, 25];

/// The entries of a download menu: the next ones, then the unread and all.
/// [onSelected] gets an entry's place in [downloadChoiceLabels].
List<ShioriMenuItem?> downloadMenuItems(
  AppLocalizations l10n, {
  required bool anime,
  required ValueChanged<int> onSelected,
}) => [
  for (final (i, label) in downloadChoiceLabels(
    l10n,
    anime: anime,
  ).indexed) ...[
    if (i == nextDownloadCounts.length) null,
    ShioriMenuItem(label: label, onSelected: () => onSelected(i)),
  ],
];

class DownloadQuickMenu extends StatelessWidget {
  final ItemType itemType;
  final Manga manga;
  final Future<void> Function(BuildContext context, List<Chapter> chapters)
  onDownload;

  const DownloadQuickMenu({
    super.key,
    required this.itemType,
    required this.manga,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final anime = itemType == ItemType.anime;
    Future<void> download(int value) async {
      if (value <= 3) {
        await queueNextDownloads(ProviderScope.containerOf(context), [
          manga,
        ], count: nextDownloadCounts[value]);
        return;
      }
      // One copy each, as the page lists them, whatever the reader skips.
      final chapters = manga.getChapterListForReading(
        followSkipSettings: false,
        toDownload: true,
      );
      final wanted = value == 5
          ? chapters
          : chapters.where((chapter) => chapter.isRead != true).toList();
      // Otherwise it would say that all are downloaded or in the queue.
      if (value == 4 && wanted.isEmpty) {
        botToast(
          anime ? l10n.no_unwatched_to_download : l10n.no_unread_to_download,
        );
        return;
      }
      await onDownload(context, wanted);
    }

    return ShioriMenuButton(
      icon: Symbols.download_rounded,
      tooltip: l10n.download,
      items: downloadMenuItems(l10n, anime: anime, onSelected: download),
    );
  }
}
