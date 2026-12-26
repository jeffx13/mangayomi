import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/modules/settings/downloads/widgets/auto_download_group.dart';
import 'package:mangayomi/modules/settings/downloads/widgets/download_limit_rows.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/modules/settings/downloads/download_location_picker.dart';

class DownloadSettings extends ConsumerWidget {
  const DownloadSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveAsCBZArchiveState = ref.watch(saveAsCBZArchiveStateProvider);
    final deleteDownloadAfterReading = ref.watch(
      deleteDownloadAfterReadingStateProvider,
    );
    final onlyOnWifiState = ref.watch(onlyOnWifiStateProvider);
    final concurrentDownloads = ref.watch(concurrentDownloadsStateProvider);
    final allowConcurrentDownloads = ref.watch(
      allowConcurrentDownloadsStateProvider,
    );
    final downloadDelaySeconds = ref.watch(downloadDelaySecondsStateProvider);
    final downloadLocation = ref.watch(downloadLocationStateProvider);
    final l10n = context.l10n;
    return Column(
      children: [
        // No heading: the tab already names them.
        ShioriSettingsGroup(
          children: [
            ShioriSettingRow(
              autofocus: isTv,
              title: l10n.download_location,
              subtitle: downloadPlace(context, downloadLocation),
              arrow: true,
              onTap: () => pickDownloadLocation(context, ref),
            ),
            ShioriSwitchRow(
              title: l10n.only_on_wifi,
              value: onlyOnWifiState,
              onChanged: (v) {
                ref.read(onlyOnWifiStateProvider.notifier).set(v);
                if (!v) releaseWifiWait(ref);
              },
            ),
            ShioriSwitchRow(
              title: l10n.keep_screen_on_while_downloading,
              subtitle: isIOS
                  ? l10n.keep_screen_on_while_downloading_subtitle
                  : null,
              value: ref.watch(keepScreenOnWhileDownloadingStateProvider),
              onChanged: (v) => ref
                  .read(keepScreenOnWhileDownloadingStateProvider.notifier)
                  .set(v),
            ),
            ShioriValueRow<int>(
              title: l10n.download_video_quality,
              description: l10n.download_video_quality_subtitle,
              value: ref.watch(downloadVideoQualityStateProvider),
              options: [
                ShioriChoice(
                  VideoDownloadChoice.first.index,
                  l10n.download_video_first,
                ),
                ShioriChoice(
                  VideoDownloadChoice.best.index,
                  l10n.download_video_best,
                ),
                ShioriChoice(
                  VideoDownloadChoice.smallest.index,
                  l10n.download_video_smallest,
                ),
              ],
              onChanged: (v) =>
                  ref.read(downloadVideoQualityStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.save_as_cbz_archive,
              value: saveAsCBZArchiveState,
              onChanged: (v) =>
                  ref.read(saveAsCBZArchiveStateProvider.notifier).set(v),
            ),
            ShioriSwitchRow(
              title: l10n.include_danmaku,
              value: ref.watch(
                danmakuOptionsStateProvider.select((o) => o.download),
              ),
              onChanged: (v) => ref
                  .read(danmakuOptionsStateProvider.notifier)
                  .set((o) => o.download = v),
            ),
            ShioriSwitchRow(
              title: l10n.delete_download_after_reading,
              value: deleteDownloadAfterReading,
              onChanged: (v) => ref
                  .read(deleteDownloadAfterReadingStateProvider.notifier)
                  .set(v),
            ),
            if (deleteDownloadAfterReading) ...[
              ShioriValueRow<int>(
                title: l10n.delete_after_reading_slot,
                description: l10n.delete_after_reading_slot_subtitle,
                value: ref.watch(deleteAfterReadingSlotStateProvider),
                options: [
                  ShioriChoice(0, l10n.delete_after_reading_last),
                  for (var n = 1; n <= 4; n++)
                    ShioriChoice(n, l10n.delete_after_reading_nth(n)),
                ],
                onChanged: (v) => ref
                    .read(deleteAfterReadingSlotStateProvider.notifier)
                    .set(v),
              ),
              ShioriSwitchRow(
                title: l10n.delete_bookmarked_after_reading,
                value: ref.watch(deleteBookmarkedAfterReadingStateProvider),
                onChanged: (v) => ref
                    .read(deleteBookmarkedAfterReadingStateProvider.notifier)
                    .set(v),
              ),
            ],
          ],
        ),
        const AutoDownloadGroup(),
        const DownloadLimitRows(),
        ShioriSettingsGroup(
          title: l10n.download_queue,
          children: [
            ShioriSwitchRow(
              title: l10n.allow_concurrent_downloads,
              subtitle: l10n.allow_concurrent_downloads_subtitle,
              value: allowConcurrentDownloads,
              onChanged: (v) => ref
                  .read(allowConcurrentDownloadsStateProvider.notifier)
                  .set(v),
            ),
            if (allowConcurrentDownloads)
              ShioriSliderRow(
                title: l10n.concurrent_downloads,
                value: concurrentDownloads.toDouble(),
                min: 1,
                // A value beyond the slider's usual range stays reachable.
                max: concurrentDownloads > 20
                    ? concurrentDownloads.toDouble()
                    : 20,
                divisions: concurrentDownloads > 20
                    ? concurrentDownloads - 1
                    : 19,
                onChanged: (v) => ref
                    .read(concurrentDownloadsStateProvider.notifier)
                    .set(v.round(), end: false),
                onChangeEnd: (v) => ref
                    .read(concurrentDownloadsStateProvider.notifier)
                    .set(v.round()),
              ),
            ShioriSliderRow(
              title: l10n.download_delay,
              subtitle: downloadDelaySeconds == 0
                  ? l10n.download_delay_subtitle
                  : null,
              value: downloadDelaySeconds.toDouble(),
              min: 0,
              max: 120,
              divisions: 120,
              valueLabel: (v) => l10n.seconds_short(v.round()),
              defaultValue: 0,
              onReset: () =>
                  ref.read(downloadDelaySecondsStateProvider.notifier).set(0),
              resetTooltip: l10n.reset,
              onChanged: (v) => ref
                  .read(downloadDelaySecondsStateProvider.notifier)
                  .set(v.round(), end: false),
              onChangeEnd: (v) => ref
                  .read(downloadDelaySecondsStateProvider.notifier)
                  .set(v.round()),
            ),
          ],
        ),
      ],
    );
  }
}
