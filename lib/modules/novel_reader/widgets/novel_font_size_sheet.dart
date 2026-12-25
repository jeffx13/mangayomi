import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

void showNovelFontSizeSheet(BuildContext context) {
  showShioriSheet<void>(
    context,
    builder: (context) => Consumer(
      builder: (context, ref, _) {
        final current = ref.watch(novelFontSizeStateProvider);
        void setSize(int size) =>
            ref.read(novelFontSizeStateProvider.notifier).set(size);

        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShioriSliderRow(
                icon: Symbols.format_size_rounded,
                title: context.l10n.font_size,
                value: current.toDouble().clamp(8, 40),
                min: 8,
                max: 40,
                divisions: 32,
                valueLabel: (v) => '${v.round()} px',
                stepTooltips: (context.l10n.decrease, context.l10n.increase),
                defaultValue: 14,
                onReset: () => setSize(14),
                resetTooltip: context.l10n.reset,
                onChanged: (v) => setSize(v.round()),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  ShioriSpace.s16,
                  0,
                  ShioriSpace.s16,
                  ShioriSpace.s16,
                ),
                child: Wrap(
                  spacing: ShioriSpace.s8,
                  runSpacing: ShioriSpace.s8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final size in [12, 14, 16, 18, 20, 24, 28])
                      ChoiceChip(
                        label: Text('$size'),
                        selected: current == size,
                        onSelected: (_) => setSize(size),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
