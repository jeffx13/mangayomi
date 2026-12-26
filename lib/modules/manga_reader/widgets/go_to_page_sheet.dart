import 'package:mangayomi/modules/widgets/go_to_field.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Asks for a page of the [count] and goes there with [onPage], counted
/// from 0.
Future<void> askForPage(
  BuildContext context, {
  required int count,
  required ValueChanged<int> onPage,
}) async {
  final page = await showShioriSheet<int>(
    context,
    title: context.l10n.reader_go_to_page,
    builder: (sheet) => GoToField<int>(
      label: '1 – $count',
      only: RegExp('[0-9]'),
      read: (typed) => switch (int.tryParse(typed)) {
        final page? when page >= 1 && page <= count => page,
        _ => null,
      },
      onGo: (page) => Navigator.pop(sheet, page),
    ),
  );
  if (page != null && context.mounted) onPage(page - 1);
}
