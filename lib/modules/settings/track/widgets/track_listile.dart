import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/modules/widgets/tracker_account_avatar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/widgets/tracker_logo.dart';
import 'package:mangayomi/utils/constant.dart';

class TrackListile extends ConsumerWidget {
  final VoidCallback onTap;
  final int id;
  final List<TrackPreference> entries;
  final String? text;
  const TrackListile({
    super.key,
    required this.onTap,
    required this.id,
    required this.entries,
    this.text,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final preference = entries.where((e) => e.syncId == id).firstOrNull;
    final isLogged = preference != null;
    // The title's sheet, which lists the trackers that lack the title.
    if (text case final text?) {
      return ShioriListRow(
        leading: TrackerLogo(syncId: id),
        // Named: by their logos alone the rows would read the same.
        title: trackInfos(id).$2,
        subtitle: text,
        trailing: const ShioriRowArrow(),
        onTap: onTap,
      );
    }
    return ShioriSettingRow(
      leading: TrackerLogo(syncId: id),
      title: trackInfos(id).$2,
      value: isLogged ? preference.accountLabel ?? l10n.log_out : l10n.login,
      trailing: isLogged
          ? Icon(
              Symbols.check_circle_rounded,
              fill: 1,
              color: c.completed.foreground,
            )
          : null,
      onTap: isLogged
          ? () => showLogOutDialog(
              context,
              serviceName: trackInfos(id).$2,
              onLogOut: () =>
                  ref.read(tracksProvider(syncId: id).notifier).logout(),
            )
          : onTap,
    );
  }
}
