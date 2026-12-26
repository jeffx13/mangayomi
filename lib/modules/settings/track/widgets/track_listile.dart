import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/modules/widgets/tracker_account_avatar.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/widgets/tracker_logo.dart';
import 'package:mangayomi/services/trackers/bangumi_tracker.dart';
import 'package:mangayomi/utils/constant.dart';

class TrackListile extends ConsumerWidget {
  final VoidCallback onTap;
  final int id;
  final List<TrackPreference> entries;
  const TrackListile({
    super.key,
    required this.onTap,
    required this.id,
    required this.entries,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final preference = entries.where((e) => e.syncId == id).firstOrNull;
    final isLogged = preference != null;
    // A Bangumi token runs out after a year at most, which is said in time.
    final days = id == TrackerProviders.bangumi.syncId
        ? bangumiTokenDaysLeft(preference)
        : null;
    return ShioriSettingRow(
      leading: TrackerLogo(syncId: id),
      title: trackInfos(id).$2,
      subtitle: days == null ? null : l10n.bangumi_token_runs_out(days),
      value: !isLogged
          ? l10n.login
          : days == null
          ? preference.accountLabel ?? l10n.log_out
          : null,
      trailing: days != null
          ? ShioriButton.quiet(label: l10n.bangumi_new_token, onPressed: onTap)
          : isLogged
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
