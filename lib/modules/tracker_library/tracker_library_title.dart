import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/modules/widgets/tracker_account_avatar.dart';
import 'package:shiori/shiori.dart';

/// Watched, so signing out drops the account from the title.
class TrackerLibraryTitle extends ConsumerWidget {
  const TrackerLibraryTitle({super.key, required this.syncId, this.kind});

  final int syncId;

  /// Which of its lists shows, where it has several.
  final String? kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(tracksProvider(syncId: syncId));
    final label = preference?.accountLabel;

    final said = [?kind, ?label].join(' · ');
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(trackInfos(syncId).$2, overflow: TextOverflow.ellipsis),
        if (said.isNotEmpty)
          Text(
            said,
            overflow: TextOverflow.ellipsis,
            style: context.shiori.caption,
          ),
      ],
    );
    if (preference == null || label == null) return words;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ShioriSpace.s12,
      children: [
        TrackerAccountAvatar(preference: preference, radius: 14),
        Flexible(child: words),
      ],
    );
  }
}
