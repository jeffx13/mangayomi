import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/player/widgets/settings/settings_drilldown.dart';

/// The settings' first page, and with [all] the one behind "More settings".
class SettingsHome extends StatelessWidget {
  const SettingsHome({
    super.key,
    required this.entries,
    required this.onOpen,
    required this.onAll,
    this.all = false,
  });

  final List<DrilldownSection> entries;
  final ValueChanged<int> onOpen;
  final VoidCallback onAll;
  final bool all;

  @override
  Widget build(BuildContext context) {
    List<int> where(bool Function(DrilldownSection entry) test) => [
      for (var i = 0; i < entries.length; i++)
        if (test(entries[i])) i,
    ];
    final featured = where((e) => e.featured);
    final rows = where((e) => !e.featured && !e.more);
    final more = where((e) => e.more);
    // Two across where large text leaves four no room for their words.
    final most = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 2 : 4;
    // Five stand as three and two: one alone would fill its row.
    final across = featured.isEmpty
        ? most
        : (featured.length / (featured.length / most).ceil()).ceil();
    Widget row(int i) =>
        _Row(entry: entries[i], onTap: () => onOpen(i), key: ValueKey(i));
    if (all) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [for (final i in more) row(i)],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (featured.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ShioriSpace.s12,
              ShioriSpace.s4,
              ShioriSpace.s12,
              ShioriSpace.s8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: ShioriSpace.s8,
              children: [
                for (var r = 0; r < featured.length; r += across)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ShioriSpace.s8,
                      children: [
                        for (final i in featured.skip(r).take(across))
                          Expanded(
                            child: _Box(
                              entry: entries[i],
                              onTap: () => onOpen(i),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        for (final i in rows) row(i),
        // One alone needs no page of its own.
        if (more.length == 1)
          row(more.single)
        else if (more.isNotEmpty) ...[
          const Divider(
            height: 1,
            indent: ShioriSpace.s16,
            endIndent: ShioriSpace.s16,
          ),
          ShioriSettingRow(
            icon: Symbols.more_horiz_rounded,
            title: context.l10n.more_settings,
            subtitle: [for (final i in more) entries[i].label].join(', '),
            arrow: true,
            onTap: onAll,
          ),
        ],
      ],
    );
  }
}

/// A featured entry: its icon, its value and its name.
class _Box extends StatelessWidget {
  const _Box({required this.entry, required this.onTap});

  final DrilldownSection entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Semantics(
      button: true,
      child: Material(
        color: c.ink2,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s4,
              vertical: ShioriSpace.s12,
            ),
            child: Column(
              // Without a value on the same lines as the boxes beside it.
              mainAxisAlignment: entry.value == null
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.center,
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: tokens.scaled(22), color: c.fg),
                  child: SizedBox(
                    height: tokens.scaled(22),
                    child: entry.glyph ?? Icon(entry.icon),
                  ),
                ),
                const SizedBox(height: ShioriSpace.s8),
                if (entry.value case final value?)
                  // A little smaller to fit, and then cut: a file's name as
                  // its quality would shrink past reading.
                  value(
                    context,
                    (text) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.textScalerOf(context)
                              .scale(ShioriSpace.s48 * 2),
                        ),
                        child: Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          // Right to left would put "1×" as "×1".
                          textDirection: text.startsWith(RegExp(r'\d'))
                              ? TextDirection.ltr
                              : null,
                          style: tokens.text.row.copyWith(
                            color: c.fg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                WholeText(
                  entry.shortLabel ?? entry.label,
                  style: tokens.caption,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({super.key, required this.entry, required this.onTap});

  final DrilldownSection entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final toggle = entry.toggle;
    if (toggle != null) {
      return ValueListenableBuilder<bool>(
        valueListenable: toggle,
        builder: (context, on, _) => ShioriSwitchRow(
          icon: entry.icon,
          title: entry.label,
          value: on,
          onChanged: entry.onToggle,
        ),
      );
    }
    Widget row(String value) => ShioriSettingRow(
      icon: entry.icon,
      title: entry.label,
      value: value,
      arrow: entry.contentBuilder != null || entry.leads ? true : null,
      onTap: onTap,
    );
    return entry.value?.call(context, row) ?? row('');
  }
}
