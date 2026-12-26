import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../alphas.dart';
import '../tokens.dart';
import 'choice.dart';
import 'list_row.dart' show rowEnd;
import 'row_words.dart';
import 'section_header.dart';
import 'setting_changes.dart';

/// Rows under a quiet label, with an optional note.
class ShioriSettingsGroup extends StatelessWidget {
  const ShioriSettingsGroup({
    super.key,
    this.title,
    required this.children,
    this.footer,
  });

  final String? title;
  final List<Widget> children;

  /// What the group's rows have in common that none of them says: a caveat,
  /// a consequence.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    return Padding(
      padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s4,
              ),
              child: ShioriGroupLabel(title!, maxLines: 2),
            ),
          ...children,
          if (footer != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s4,
                ShioriSpace.s16,
                0,
              ),
              child: Text(
                footer!,
                style: tokens.text.meta.copyWith(color: tokens.color.fgMuted),
              ),
            ),
        ],
      ),
    );
  }
}

/// A setting that opens a screen, a sheet or an action.
class ShioriSettingRow extends StatefulWidget {
  const ShioriSettingRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.icon,
    this.leading,
    this.trailing,
    this.arrow,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.autofocus = false,
  });

  final String title;

  /// What the setting does, where its title doesn't say.
  final String? subtitle;

  /// What it is set to, at the end of the row before the arrow.
  final String? value;

  /// The arrow at the row's end, which says that a tap opens something. Where
  /// not given, a row with a [value] and a tap has one.
  final bool? arrow;

  /// A leading `Symbols.*_rounded` glyph.
  final IconData? icon;

  /// In the icon's place: a logo.
  final Widget? leading;

  /// In the arrow's place.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  /// For an action that deletes or resets: the title in the error colour.
  final bool destructive;

  /// Takes focus when the screen opens: the first row of a TV screen.
  final bool autofocus;

  @override
  State<ShioriSettingRow> createState() => _ShioriSettingRowState();
}

class _ShioriSettingRowState extends State<ShioriSettingRow> {
  /// Since a tap, what the row shows changing is a person's change.
  bool _tapped = false;

  @override
  void didUpdateWidget(ShioriSettingRow old) {
    super.didUpdateWidget(old);
    if (widget.title != old.title) {
      _tapped = false;
    } else if (_tapped &&
        // A destructive row, or one that opens nothing, acts and sets nothing.
        !widget.destructive &&
        widget.arrow != false &&
        (widget.value != old.value || widget.subtitle != old.subtitle)) {
      _tapped = false;
      final tell = ShioriSettingChanges.of(context);
      final title = widget.title;
      // Told after the build, which whoever hears it may not change.
      WidgetsBinding.instance.addPostFrameCallback((_) => tell?.call(title));
    }
  }

  @override
  Widget build(BuildContext context) {
    // Depended on here, so that didUpdateWidget may read it.
    ShioriSettingChanges.of(context);
    final ShioriSettingRow(
      :title,
      :subtitle,
      :icon,
      :leading,
      :trailing,
      :enabled,
      :destructive,
      :autofocus,
    ) = widget;
    final onTap = widget.onTap;
    final tokens = context.shiori;
    final scheme = Theme.of(context).colorScheme;
    final error = destructive ? scheme.error : null;
    final value = widget.value ?? '';
    final arrow =
        trailing == null && (widget.arrow ?? value.isNotEmpty && onTap != null);
    final lead = leading ?? _leading(icon, error);
    return _Surface(
      ListTile(
        autofocus: autofocus,
        enabled: enabled,
        // The arrow stands close to the value, the icon where it always does.
        horizontalTitleGap: arrow ? ShioriSpace.s4 : null,
        leading: lead == null
            ? null
            : Padding(
                padding: EdgeInsetsDirectional.only(
                  end: arrow ? ShioriSpace.s12 : 0,
                ),
                child: lead,
              ),
        title: _words(
          tokens,
          title: Text(title, style: TextStyle(color: error)),
          value: value,
          note: subtitle,
          enabled: enabled,
        ),
        trailing: arrow ? const ShioriRowArrow() : trailing,
        contentPadding: EdgeInsetsDirectional.only(
          start: ShioriSpace.s16,
          end: rowEnd(trailing),
        ),
        minTileHeight: tokens.density.rowHeight,
        onTap: onTap == null
            ? null
            : () {
                _tapped = true;
                onTap();
              },
      ),
    );
  }
}

/// The arrow at the end of a row that opens something, in rows of other makes
/// too.
class ShioriRowArrow extends StatelessWidget {
  const ShioriRowArrow({super.key});

  @override
  Widget build(BuildContext context) => Icon(
    Symbols.chevron_right_rounded,
    size: context.shiori.scaled(20),
    color: Theme.of(context).colorScheme.outline,
  );
}

/// A setting that is on or off. The whole row toggles it.
class ShioriSwitchRow extends StatelessWidget {
  const ShioriSwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final bool autofocus;

  /// Null disables the row.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final words = _words(
      tokens,
      title: Text(title),
      note: subtitle,
      enabled: onChanged != null,
    );
    final tell = ShioriSettingChanges.of(context);
    final changed = onChanged;
    final ValueChanged<bool>? told = changed == null
        ? null
        : (on) {
            tell?.call(title);
            changed(on);
          };
    if (tokens.density == ShioriDensity.tv) {
      // Scaled on a TV, where a phone's switch is too small; the row stays the
      // one focus target.
      return _Surface(
        MergeSemantics(
          child: Semantics(
            toggled: value,
            child: ListTile(
              autofocus: autofocus,
              enabled: told != null,
              leading: _leading(icon),
              title: words,
              minTileHeight: tokens.density.rowHeight,
              onTap: told == null ? null : () => told(!value),
              trailing: ExcludeFocus(
                child: IgnorePointer(
                  // Gives back the room the scale takes, so the switch stays on
                  // the margin.
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 52 * (tokens.density.typeScale - 1) / 2,
                    ),
                    child: Transform.scale(
                      scale: tokens.density.typeScale,
                      child: Switch(value: value, onChanged: told),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return _Surface(
      SwitchListTile(
        autofocus: autofocus,
        secondary: _leading(icon),
        title: words,
        value: value,
        onChanged: told,
        minTileHeight: tokens.density.rowHeight,
      ),
    );
  }
}

/// One of several values, shown in the row; a tap opens [showShioriChoice].
class ShioriValueRow<T> extends StatelessWidget {
  const ShioriValueRow({
    super.key,
    required this.title,
    this.icon,
    required this.value,
    required this.options,
    required this.onChanged,
    this.description,
    this.autofocus = false,
    this.searchHint,
    this.noMatchesLabel,
    this.unknownLabel,
  });

  final String title;
  final IconData? icon;
  final T value;
  final List<ShioriChoice<T>> options;

  /// Null disables the row.
  final ValueChanged<T>? onChanged;

  /// What the setting does, under its title, when that doesn't say.
  final String? description;
  final bool autofocus;

  /// A search field over the options, for a long list (languages).
  final String? searchHint;

  /// Shown when the search matches nothing.
  final String? noMatchesLabel;

  /// Shown instead of the raw value when [value] is not among [options], so
  /// a setting that needs picking again says so.
  final String? unknownLabel;

  @override
  Widget build(BuildContext context) {
    final current = options.where((o) => o.value == value).firstOrNull;
    final label = current?.label ?? unknownLabel ?? '$value';
    return ShioriSettingRow(
      autofocus: autofocus,
      title: title,
      icon: icon,
      enabled: onChanged != null,
      subtitle: description,
      value: label,
      onTap: onChanged == null
          ? null
          : () async {
              final picked = await showShioriChoice<T>(
                context,
                title: title,
                options: options,
                selected: value,
                searchHint: searchHint,
                noMatchesLabel: noMatchesLabel,
              );
              if (picked != null && picked != value) onChanged!(picked);
            },
    );
  }
}

/// Rows paint their ink on their own surface, so a row set on a card or a
/// coloured panel still shows its press and focus.
class _Surface extends StatelessWidget {
  const _Surface(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(type: MaterialType.transparency, child: child);
}

/// A row's words, as [RowWords] lays them out.
Widget _words(
  ShioriTokens tokens, {
  required Text title,
  String value = '',
  String? note,
  required bool enabled,
}) {
  final muted = enabled
      ? tokens.color.fgMuted
      : tokens.color.fg.withValues(alpha: Alphas.disabled);
  return RowWords(
    title: title,
    value: value.isEmpty
        ? null
        : Text(value, style: tokens.text.row.copyWith(color: muted)),
    note: note == null || note.isEmpty
        ? null
        : Text(note, style: tokens.text.meta.copyWith(color: muted)),
  );
}

/// A row's leading glyph, at the density's scale like the text beside it:
/// a TV row's title is a third larger, and so is its icon.
Widget? _leading(IconData? icon, [Color? color]) =>
    icon == null ? null : _LeadingIcon(icon, color);

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon(this.icon, this.color);

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Icon(icon, color: color, size: context.shiori.scaled(24));
}
