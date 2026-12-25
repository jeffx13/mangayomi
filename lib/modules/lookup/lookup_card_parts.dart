import 'dart:math' as math;

import 'package:mangayomi/modules/lookup/dictionary.dart' show findWord;
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The word is in bold.
class SavedSentence extends StatelessWidget {
  const SavedSentence(this.sentence, this.word, {super.key, this.style});

  final String sentence, word;

  /// Instead of the muted italics of a sheet.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final at = findWord(sentence, word);
    return InOwnDirection(
      sentence,
      child: Text.rich(
        TextSpan(
          style:
              style ??
              TextStyle(
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
          children: switch (at) {
            null => [TextSpan(text: sentence)],
            (final from, final to) => [
              TextSpan(text: sentence.substring(0, from)),
              TextSpan(
                text: sentence.substring(from, to),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              TextSpan(text: sentence.substring(to)),
            ],
          },
        ),
      ),
    );
  }
}

/// How tall the row with the pills is.
double lookupRowHeight(BuildContext context) {
  final tokens = context.shiori;
  return math.max(
    math.min(tokens.density.minTarget, 44),
    MediaQuery.textScalerOf(context).scale(tokens.text.row.fontSize!) * 1.3 +
        14,
  );
}

/// Names where the answer comes from, or the language it is in; a tap lists
/// the others at it.
class LookupPill extends StatelessWidget {
  const LookupPill(
    this.label, {
    super.key,
    required this.tooltip,
    required this.onTap,
  });

  final String label;

  /// What it picks.
  final String tooltip;

  /// Gets the pill's own context, for a list to open at.
  final void Function(BuildContext pill) onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Semantics(
      button: true,
      label: '$tooltip: $label',
      excludeSemantics: true,
      onTap: () => onTap(context),
      child: Tooltip(
        message: tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(context),
          child: SizedBox(
            height: lookupRowHeight(context),
            child: Center(
              widthFactor: 1,
              child: Material(
                color: c.ink2,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onTap(context),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.text.row.copyWith(
                              color: c.fg,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Symbols.keyboard_arrow_down_rounded,
                          size: tokens.scaled(18),
                          color: c.fgMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Along the bottom, in reach of a thumb.
class LookupSides extends StatelessWidget {
  const LookupSides({
    super.key,
    required this.shown,
    required this.short,
    required this.onSide,
    required this.onMore,
    this.beside = false,
  });

  /// The side on show: `dictionary`, `translate` or `ask`.
  final String shown;

  /// Whether the selection is a word or phrase: a passage has no entry.
  final bool short;
  final ValueChanged<String> onSide;

  /// Gets the button's own context, for a list to open at.
  final void Function(BuildContext button) onMore;

  /// A name stands beside its picture, in a card wide enough.
  final bool beside;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Three names have to stand side by side.
    maxScaleFactor: 1.5,
    child: Builder(builder: _row),
  );

  Widget _row(BuildContext context) {
    final l10n = context.l10n;
    final sides = [
      (
        id: 'dictionary',
        name: l10n.book_dictionary,
        icon: Symbols.menu_book_rounded,
        on: short,
      ),
      (
        id: 'translate',
        name: l10n.book_translate,
        icon: Symbols.translate_rounded,
        on: true,
      ),
      (id: 'ask', name: l10n.ask_ai, icon: Symbols.forum_rounded, on: true),
    ];
    final tokens = context.shiori;
    final c = tokens.color;
    final scaler = MediaQuery.textScalerOf(context);
    final target = tokens.density.minTarget;
    final name = beside ? tokens.text.row : tokens.text.meta;
    final line = scaler.scale(name.fontSize!);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline, width: 0.5)),
      ),
      child: SizedBox(
        height: beside
            ? math.max(target, line + 24)
            : tokens.scaled(26) + line * 1.3 + 8,
        child: Row(
          children: [
            const SizedBox(width: 6),
            for (final side in sides)
              Expanded(child: _side(context, side, name)),
            Builder(
              builder: (context) => IconButton(
                tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                constraints: BoxConstraints.tightFor(
                  width: math.max(target, 52),
                  height: target,
                ),
                icon: const Icon(Symbols.more_horiz_rounded),
                onPressed: () => onMore(context),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  Widget _side(
    BuildContext context,
    ({String id, String name, IconData icon, bool on}) side,
    TextStyle style,
  ) {
    final tokens = context.shiori;
    final c = tokens.color;
    final on = side.id == shown;
    final icon = Icon(
      side.icon,
      size: tokens.scaled(22),
      fill: on ? 1 : 0,
      color: on ? c.fg : c.fgMuted,
    );
    // A side is no use with its name cut short.
    final name = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        side.name,
        maxLines: 1,
        style: style.copyWith(
          color: on ? c.fg : c.fgMuted,
          fontWeight: on ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
    Widget pill(Widget child, EdgeInsets padding) => AnimatedContainer(
      duration: ShioriMotion.of(context, ShioriMotion.fast),
      padding: padding,
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: on ? c.chosen : c.chosen.withValues(alpha: 0),
      ),
      child: child,
    );
    return Semantics(
      button: true,
      enabled: side.on,
      selected: on,
      label: side.name,
      excludeSemantics: true,
      onTap: side.on ? () => onSide(side.id) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(ShioriShape.card),
        onTap: side.on ? () => onSide(side.id) : null,
        child: Opacity(
          opacity: side.on ? 1 : Alphas.disabled,
          child: Center(
            child: beside
                ? pill(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        icon,
                        const SizedBox(width: 6),
                        Flexible(child: name),
                      ],
                    ),
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      pill(
                        icon,
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
                      ),
                      const SizedBox(height: 1),
                      name,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// A tap anywhere on its line counts.
class LookupMore extends StatelessWidget {
  const LookupMore(
    this.label, {
    super.key,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: AlignmentDirectional.centerStart,
        minimumSize: Size.square(lookupRowHeight(context)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      iconAlignment: IconAlignment.end,
      icon: Icon(
        open ? Symbols.expand_less_rounded : Symbols.expand_more_rounded,
        size: context.shiori.scaled(20),
      ),
      label: Text(label),
      onPressed: onTap,
    ),
  );
}

/// A word or a question to tap.
class LookupChip extends StatelessWidget {
  const LookupChip(this.label, {super.key, required this.onTap, this.mark});

  final String label;
  final VoidCallback onTap;

  /// Says, after the label, what a tap does anew.
  final ({IconData icon, String name})? mark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Semantics(
      button: true,
      label: mark == null ? label : '$label, ${mark!.name}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Material(
            type: MaterialType.transparency,
            shape: StadiumBorder(side: BorderSide(color: c.hairline)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        style: tokens.text.row.copyWith(
                          color: c.fg,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (mark case final mark?)
                      Icon(
                        mark.icon,
                        size: tokens.scaled(16),
                        color: c.fgMuted,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LookupNote extends StatelessWidget {
  const LookupNote(this.text, {super.key, this.action, this.onAction});
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (action case final a?)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: Size.square(context.shiori.density.minTarget),
              ),
              onPressed: onAction,
              child: Text(a),
            ),
        ],
      ),
    );
  }
}

/// Shaped like the answer to come, so that the card doesn't jump.
class LookupSkeleton extends StatelessWidget {
  const LookupSkeleton({super.key, this.bilingual = false}) : _text = false;
  const LookupSkeleton.text({super.key}) : bilingual = false, _text = true;

  final bool bilingual;
  final bool _text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant
        .withValues(alpha: 0.12);
    Widget bar(double width, double height) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: width,
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(ShioriShape.pill),
          ),
        ),
      ),
    );
    if (_text) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [bar(0.96, 12), bar(0.88, 12), bar(0.55, 12)],
      );
    }
    Widget row() => Padding(
      // A dictionary's senses are numbered at their side.
      padding: EdgeInsetsDirectional.only(start: bilingual ? 20 : 0, bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [bar(0.5, 16), if (bilingual) bar(0.85, 12)],
      ),
    );
    return Column(children: [row(), row()]);
  }
}
