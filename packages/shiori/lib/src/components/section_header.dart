import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'loading.dart';

/// The heading of a group inside a screen: "Chapters · 127",
/// "CONTINUE READING".
class ShioriSectionHeader extends StatelessWidget {
  const ShioriSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.overline = false,
    this.actionLabel,
    this.onAction,
    this.actionBusy = false,
    this.trailing,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      ShioriSpace.s16,
      ShioriSpace.s16,
      ShioriSpace.s8,
      ShioriSpace.s8,
    ),
  });

  final String title;

  /// Shown after the title, in muted tabular figures.
  final int? count;

  /// A [ShioriGroupLabel] instead of a heading, for quieter groups: the same
  /// label as a group of settings.
  final bool overline;

  /// An action at the end of the row ("Show all"), shown with [onAction].
  final String? actionLabel;
  final VoidCallback? onAction;

  /// The action is under way: a spinner takes the label's place, in the same
  /// button, so it sits on the same margin and the header keeps its height.
  final bool actionBusy;

  /// An icon button after the action, with the same full tap target.
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final style = overline
        ? _labelStyle(tokens, title)
        : tokens.text.section.copyWith(color: tokens.color.fg);
    final text = overline ? shioriUpperCase(context, title) : title;
    final hasAction =
        actionBusy ||
        trailing != null ||
        (actionLabel != null && onAction != null);
    final hasLabel = actionBusy || (actionLabel != null && onAction != null);
    // The action's tap target is taller than the label: take the difference out
    // of the padding.
    var resolved = padding.resolve(Directionality.of(context));
    if (hasAction) {
      final line = (style.fontSize ?? 14) * (style.height ?? 1.2);
      final excess = ((tokens.density.minTarget - line) / 2).clamp(
        0.0,
        double.infinity,
      );
      resolved = resolved.copyWith(
        top: (resolved.top - excess).clamp(0.0, double.infinity),
        bottom: (resolved.bottom - excess).clamp(0.0, double.infinity),
      );
    }
    return Padding(
      padding: resolved,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: text,
                  children: [
                    if (count != null)
                      TextSpan(
                        text: ' · $count',
                        style: TextStyle(
                          color: tokens.color.fgMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                semanticsLabel: count == null ? title : '$title · $count',
                style: style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (hasLabel)
            TextButton(
              onPressed: actionBusy ? null : onAction,
              style: TextButton.styleFrom(
                // Narrower than the button's minimum, a spinner would float
                // inside the margin the label ends on.
                alignment: AlignmentDirectional.centerEnd,
                foregroundColor: tokens.color.fg,
                textStyle: tokens.text.meta.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: actionBusy
                  ? Semantics(
                      label: actionLabel,
                      liveRegion: true,
                      child: const ShioriLoading.inline(),
                    )
                  : Text(actionLabel!),
            ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A group's title, in capitals and announced as a heading, without padding.
class ShioriGroupLabel extends StatelessWidget {
  const ShioriGroupLabel(
    this.title, {
    super.key,
    this.maxLines = 1,
    this.color,
    this.textAlign,
  });

  final String title;
  final int maxLines;

  /// In place of the muted text color.
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        shioriUpperCase(context, title),
        semanticsLabel: title,
        style: _labelStyle(context.shiori, title).copyWith(color: color),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// The label's letters stand apart, but not in a script whose letters join or
/// carry marks (Arabic, Devanagari, Thai): spacing would tear those.
TextStyle _labelStyle(ShioriTokens tokens, String text) =>
    _joinedScript.hasMatch(text)
    ? tokens.groupLabel.copyWith(letterSpacing: 0)
    : tokens.groupLabel;

final _joinedScript = RegExp(r'[\u0600-\u0E7F]');

/// Upper-cases a group label by the app's language: Turkish and Azerbaijani
/// pair i with İ and ı with I.
String shioriUpperCase(BuildContext context, String text) {
  final lang = Localizations.maybeLocaleOf(context)?.languageCode;
  if (lang == 'tr' || lang == 'az') {
    text = text.replaceAll('i', 'İ').replaceAll('ı', 'I');
  }
  return text.toUpperCase();
}
