import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_glyph.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The reading modes manga and long strips open in, as settings rows.
class DefaultReadingModeRows extends ConsumerWidget {
  const DefaultReadingModeRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final options = [
      for (final mode in ReaderMode.values)
        ShioriChoice(
          mode,
          getReaderModeName(mode, context),
          leading: ReaderModeGlyph(mode),
        ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShioriValueRow<ReaderMode>(
          autofocus: isTv,
          title: l10n.reading_mode_manga,
          value: ref.watch(defaultReadingModeStateProvider),
          options: options,
          onChanged: ref.read(defaultReadingModeStateProvider.notifier).set,
        ),
        ShioriValueRow<ReaderMode>(
          title: l10n.reading_mode_strips,
          description: l10n.reading_mode_strips_info,
          value: ref.watch(stripReadingModeStateProvider),
          options: options,
          onChanged: ref.read(stripReadingModeStateProvider.notifier).set,
        ),
      ],
    );
  }
}
