import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const _rooms = [0, 5, 10, 20, 50];

String _size(BuildContext context, int gb) => gb == 0
    ? context.l10n.danmaku_no_limit
    : (gb * 1000 * 1000 * 1000).formattedFileSize();

/// Asks what downloads by themselves may take, and keeps it.
Future<void> pickDownloadRoom(BuildContext context) async {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  final now = container.read(downloadRoomStateProvider);
  var picked = await showShioriChoice<int>(
    context,
    title: l10n.download_room,
    message: l10n.download_room_desc,
    selected: _rooms.contains(now) ? now : -1,
    options: [
      for (final gb in _rooms) ShioriChoice(gb, _size(context, gb)),
      ShioriChoice(
        -1,
        l10n.custom,
        subtitle: _rooms.contains(now) ? null : _size(context, now),
      ),
    ],
  );
  if (picked == -1) {
    if (!context.mounted) return;
    final typed = await showShioriPrompt(
      context,
      title: l10n.download_room,
      label: 'GB',
      initialValue: now > 0 ? '$now' : '',
      confirmLabel: l10n.ok,
      keyboardType: TextInputType.number,
    );
    picked = int.tryParse(typed?.trim() ?? '');
  }
  if (picked == null || picked < 0 || picked == now) return;
  container.read(downloadRoomStateProvider.notifier).set(picked);
  releaseDownloadLimits(container);
}

/// The limits on what downloads by itself: the room and the hours.
class DownloadLimitRows extends ConsumerWidget {
  const DownloadLimitRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final room = ref.watch(downloadRoomStateProvider);
    final hours = ref.watch(downloadHoursStateProvider);
    void set({bool? only, int? from, int? to}) {
      ref
          .read(downloadHoursStateProvider.notifier)
          .set(only: only, from: from, to: to);
      releaseDownloadLimits(ProviderScope.containerOf(context, listen: false));
    }

    Widget time(String title, int minute, ValueChanged<int> onPicked) {
      final at = TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
      return ShioriSettingRow(
        title: title,
        value: at.format(context),
        onTap: () async {
          final picked = await showTimePicker(
            context: context,
            initialTime: at,
            helpText: title,
          );
          if (picked != null) onPicked(picked.hour * 60 + picked.minute);
        },
      );
    }

    return ShioriSettingsGroup(
      title: l10n.download_limits,
      children: [
        ShioriSettingRow(
          title: l10n.download_room,
          subtitle: l10n.download_room_desc,
          value: _size(context, room),
          onTap: () => pickDownloadRoom(context),
        ),
        ShioriSwitchRow(
          title: l10n.download_hours_only,
          subtitle: l10n.download_hours_only_desc,
          value: hours.only,
          onChanged: (v) => set(only: v),
        ),
        if (hours.only) ...[
          time(l10n.download_hours_from, hours.from, (v) => set(from: v)),
          time(l10n.download_hours_to, hours.to, (v) => set(to: v)),
        ],
      ],
    );
  }
}
