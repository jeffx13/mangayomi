import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/utils/reading_kind.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_glyph.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:shiori/shiori.dart';

/// [ReaderModePicker] for [manga], beside the default of its kind.
class SeriesReaderModePicker extends ConsumerWidget {
  const SeriesReaderModePicker({
    super.key,
    required this.manga,
    required this.mode,
    required this.onChanged,
    required this.onUseDefault,
    required this.onSetDefault,
  });

  final Manga manga;
  final ReaderMode mode;
  final ValueChanged<ReaderMode> onChanged;
  final VoidCallback onUseDefault;
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final longStrip = isLongStrip(manga);
    return ReaderModePicker(
      mode: mode,
      defaultMode: ref.watch(
        longStrip
            ? stripReadingModeStateProvider
            : defaultReadingModeStateProvider,
      ),
      longStrip: longStrip,
      seriesName: manga.name ?? '',
      onChanged: onChanged,
      onUseDefault: onUseDefault,
      onSetDefault: onSetDefault,
    );
  }
}

/// The reading modes of one series as tiles that show their direction.
class ReaderModePicker extends StatelessWidget {
  const ReaderModePicker({
    super.key,
    required this.mode,
    required this.defaultMode,
    this.longStrip = false,
    required this.seriesName,
    required this.onChanged,
    required this.onUseDefault,
    required this.onSetDefault,
  });

  /// The mode this series reads in.
  final ReaderMode mode;
  final ReaderMode defaultMode;

  /// Whether the default spoken of is long strips' or manga's.
  final bool longStrip;
  final String seriesName;
  final ValueChanged<ReaderMode> onChanged;

  /// Has the series follow the default again.
  final VoidCallback onUseDefault;

  /// Makes [mode] the default for every series of its kind without one of
  /// its own.
  final VoidCallback onSetDefault;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.shiori;
    final c = tokens.color;
    final differs = mode != defaultMode;
    final defaultName = getReaderModeName(defaultMode, context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
      child: Column(
        // As tall as the tiles: in a sheet, a full column stretched it to
        // nine tenths of the screen.
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ShioriSpace.s8,
        children: [
          // The sheet's title, as on every Shiori sheet.
          Text(
            l10n.reading_mode_for(seriesName),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens.text.section.copyWith(color: c.fg),
          ),
          // Equal columns: fixed tiles left a gap in each row and cut longer names.
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = ShioriSpace.s8;
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final least = tokens.scaled(112) * math.max(1, textScale);
              final columns = math.max(
                textScale > 1.3 ? 2 : 3,
                ((constraints.maxWidth + gap) / (least + gap)).floor(),
              );
              final width =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final m in ReaderMode.values)
                    _ModeTile(
                      mode: m,
                      width: width,
                      selected: m == mode,
                      onTap: () => onChanged(m),
                    ),
                ],
              );
            },
          ),
          if (differs)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  longStrip
                      ? l10n.default_strip_is(defaultName)
                      : l10n.default_manga_is(defaultName),
                  style: tokens.caption,
                ),
                ShioriButton.quiet(
                  label: l10n.use_default,
                  icon: Symbols.restart_alt_rounded,
                  onPressed: onUseDefault,
                ),
              ],
            ),
          if (differs)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShioriButton.secondary(
                label: longStrip
                    ? l10n.set_default_strip
                    : l10n.set_default_manga,
                icon: Symbols.star_rounded,
                onPressed: onSetDefault,
              ),
            )
          else
            Text(
              longStrip ? l10n.is_default_strip : l10n.is_default_manga,
              style: tokens.caption.copyWith(color: c.fgMuted),
            ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.mode,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final ReaderMode mode;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final fg = selected ? c.accentInk : c.fgMuted;
    const lineHeight = 1.3;
    final textScaler = MediaQuery.textScalerOf(context);
    final lines = textScaler.scale(1) > 1.3 ? 3 : 2;
    final label = tokens.text.meta.copyWith(
      color: selected ? c.fg : c.fgMuted,
      fontWeight: selected ? FontWeight.w700 : null,
      height: lineHeight,
    );
    final labelHeight =
        lines * lineHeight * textScaler.scale(label.fontSize ?? 12);
    final icon = ReaderModeGlyph(
      mode,
      size: tokens.scaled(28),
      color: fg,
      filled: selected,
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? c.chosen : c.ink2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          side: BorderSide(
            color: selected ? c.accent : Colors.transparent,
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ShioriSpace.s4,
                vertical: ShioriSpace.s12,
              ),
              child: Column(
                spacing: ShioriSpace.s4,
                children: [
                  icon,
                  // As many lines kept for every name, so the tiles line up in
                  // even rows whatever their name's length.
                  SizedBox(
                    height: labelHeight,
                    child: Center(
                      child: Text(
                        getReaderModeName(mode, context),
                        textAlign: TextAlign.center,
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        style: label,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
