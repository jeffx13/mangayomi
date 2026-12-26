import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/more/widgets/dialog_actions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';
import 'package:material_ui/material_ui.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:shiori/shiori.dart';

/// [at] is the chapter or episode read so far.
Future<TrackStatus?> pickListingStatus(
  BuildContext context, {
  required String tracker,
  required ItemType itemType,
  required List<TrackStatus> offered,
  required int at,
}) {
  final l10n = context.l10n;
  final isManga = itemType != ItemType.anime;
  final first = isManga ? TrackStatus.reading : TrackStatus.watching;
  final statuses = [
    first,
    isManga ? TrackStatus.planToRead : TrackStatus.planToWatch,
    TrackStatus.completed,
    TrackStatus.onHold,
    TrackStatus.dropped,
    isManga ? TrackStatus.reReading : TrackStatus.reWatching,
  ].where(offered.contains);
  return showShioriChoice<TrackStatus>(
    context,
    title: l10n.tracker_add_as(tracker),
    selected: first,
    options: [
      for (final status in statuses)
        ShioriChoice(
          status,
          getTrackStatus(status, context),
          subtitle: status != first || at <= 0
              ? null
              : isManga
              ? l10n.tracker_at_chapter(at)
              : l10n.tracker_at_episode(at),
        ),
    ],
  );
}

Future<TrackStatus?> pickTrackStatus(
  BuildContext context, {
  required TrackStatus selected,
  required List<TrackStatus> offered,
}) => showShioriChoice<TrackStatus>(
  context,
  title: context.l10n.status,
  selected: selected,
  options: [
    for (final status in offered)
      ShioriChoice(status, getTrackStatus(status, context)),
  ],
);

Future<int?> pickTrackScore(
  BuildContext context, {
  required int? selected,
  required TrackState tracker,
}) {
  final step = tracker.getScoreStep();
  return showShioriChoice<int>(
    context,
    title: context.l10n.score,
    selected: selected,
    options: [
      for (var v = 0; v <= tracker.getScoreMaxValue(); v += step)
        ShioriChoice(v, v == 0 ? '–' : tracker.getTextMapper('$v')),
    ],
  );
}

Future<int?> pickTrackProgress(
  BuildContext context, {
  required Track track,
  required ItemType itemType,
}) {
  final l10n = context.l10n;
  final value = track.lastChapterRead ?? 0;
  return _pickNumber(
    context,
    title: itemType != ItemType.anime ? l10n.chapters : l10n.episodes,
    selected: value,
    first: 0,
    last: progressPickerMax(track.totalChapter ?? 0, value),
  );
}

Future<int?> pickTrackVolumes(BuildContext context, {required Track track}) {
  final value = track.volumes ?? 0;
  return _pickNumber(
    context,
    title: context.l10n.tracker_volumes,
    selected: value,
    first: 0,
    last: progressPickerMax(track.totalVolumes ?? 0, value),
  );
}

/// The one of the episodes from [first] to [last] that [season] begins at.
Future<int?> pickEpisode(
  BuildContext context, {
  required String? season,
  required int selected,
  required int first,
  required int last,
}) => _pickNumber(
  context,
  title: context.l10n.tracker_begins_title,
  note: season,
  selected: selected,
  first: first,
  last: last,
);

Widget _noted(BuildContext context, String? note, Widget wheel) => note == null
    ? wheel
    : Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            note,
            textAlign: TextAlign.center,
            style: context.shiori.text.meta.copyWith(
              color: context.shiori.color.fgMuted,
            ),
          ),
          wheel,
        ],
      );

/// A wheel, not a list: the count runs to the thousands.
Future<int?> _pickNumber(
  BuildContext context, {
  required String title,
  String? note,
  required int selected,
  required int first,
  required int last,
}) async {
  var value = selected;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => ShioriDialog(
      title: title,
      content: StatefulBuilder(
        builder: (context, setState) => _noted(
          context,
          note,
          NumberPicker(
            value: value,
            minValue: first,
            maxValue: last,
            haptics: true,
            textStyle: context.shiori.text.row.copyWith(
              color: context.shiori.color.fgMuted,
            ),
            selectedTextStyle: context.shiori.text.seriesTitle.copyWith(
              color: context.shiori.color.fg,
              fontWeight: FontWeight.w700,
            ),
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
      actions: dialogCancelConfirmActions(
        dialogContext: dialogContext,
        confirmLabel: context.l10n.ok,
      ),
    ),
  );
  return confirmed == true ? value : null;
}

/// A day in epoch milliseconds; [selected] where one is set.
Future<int?> pickTrackDate(
  BuildContext context,
  WidgetRef ref, {
  required String label,
  required int? selected,
}) async {
  final date = await showDatePicker(
    helpText: label,
    locale: ref.read(l10nLocaleStateProvider),
    context: context,
    initialDate: selected != null && selected > 0
        ? DateTime.fromMillisecondsSinceEpoch(selected)
        : DateTime.now(),
    firstDate: DateTime(1900),
    lastDate: DateTime(2100),
  );
  return date?.millisecondsSinceEpoch;
}
