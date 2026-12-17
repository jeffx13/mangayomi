import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:numberpicker/numberpicker.dart';
import 'package:shiori/shiori.dart';

/// Asks for a number between [from] and [to] on a wheel that opens at
/// [value]; null when canceled.
Future<int?> pickOnWheel(
  BuildContext context, {
  required String title,
  required String Function(int number) label,
  required int value,
  required int from,
  required int to,
  int step = 1,
}) {
  var picked = value.clamp(from, to);
  return showDialog<int>(
    context: context,
    builder: (context) => ShioriDialog(
      title: title,
      content: StatefulBuilder(
        builder: (context, setState) => NumberPicker(
          value: picked,
          minValue: from,
          maxValue: to,
          step: step,
          haptics: true,
          textStyle: context.shiori.text.row.copyWith(
            color: context.shiori.color.fgMuted,
          ),
          selectedTextStyle: context.shiori.text.seriesTitle.copyWith(
            color: context.shiori.color.accentInk,
          ),
          textMapper: (number) => label(int.parse(number)),
          onChanged: (number) => setState(() => picked = number),
        ),
      ),
      actions: [
        ShioriButton.quiet(
          label: context.l10n.cancel,
          onPressed: () => Navigator.pop(context),
        ),
        ShioriButton(
          label: context.l10n.ok,
          onPressed: () => Navigator.pop(context, picked),
        ),
      ],
    ),
  );
}
