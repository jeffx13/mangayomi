import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';

/// The field one searches with, on a page or a sheet: a filled line with a
/// magnifier, and a cross that empties it while it holds something.
class ShioriSearchField extends StatefulWidget {
  const ShioriSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
  }) : onTap = null;

  /// Looks like the field of the page it opens, where the keyboard comes up.
  const ShioriSearchField.opens({
    super.key,
    required this.hint,
    required VoidCallback this.onTap,
  }) : controller = null,
       focusNode = null,
       autofocus = false,
       onChanged = null,
       onSubmitted = null,
       onCleared = null;

  final String hint;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Also hears of it when the cross empties the field.
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The cross emptied the field.
  final VoidCallback? onCleared;
  final VoidCallback? onTap;

  @override
  State<ShioriSearchField> createState() => _ShioriSearchFieldState();
}

class _ShioriSearchFieldState extends State<ShioriSearchField> {
  TextEditingController? _ownText;
  FocusNode? _ownFocus;

  TextEditingController get _text =>
      widget.controller ?? (_ownText ??= TextEditingController());
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void dispose() {
    _ownText?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  void _clear() {
    _text.clear();
    widget.onChanged?.call('');
    widget.onCleared?.call();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final fill = c.fg.withValues(alpha: Alphas.tint);
    final radius = BorderRadius.circular(ShioriShape.card);
    final hint = tokens.text.body.copyWith(color: c.fgMuted);
    if (widget.onTap case final onTap?) {
      return Semantics(
        button: true,
        child: Material(
          color: fill,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: tokens.density.minTarget),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ShioriSpace.s12,
                  vertical: ShioriSpace.s8,
                ),
                child: Row(
                  spacing: ShioriSpace.s12,
                  children: [
                    Icon(Symbols.search_rounded, color: c.fgMuted),
                    Expanded(
                      child: Text(
                        widget.hint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: hint,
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
    final border = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    final style = tokens.text.body.copyWith(color: c.fg);
    return ListenableBuilder(
      listenable: Listenable.merge([_text, _focus]),
      builder: (context, _) {
        final decoration = InputDecoration(
          hintText: widget.hint,
          hintStyle: hint,
          hintMaxLines: 1,
          filled: true,
          fillColor: fill,
          border: border,
          enabledBorder: border,
          // A finger has the keyboard to go by; keys and the remote do not.
          focusedBorder:
              FocusManager.instance.highlightMode ==
                  FocusHighlightMode.traditional
              ? border.copyWith(
                  borderSide: BorderSide(color: c.accent, width: 2),
                )
              : border,
          prefixIcon: Icon(Symbols.search_rounded, color: c.fgMuted),
          suffixIcon: _text.text.isEmpty
              ? null
              : IconButton(
                  tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                  onPressed: _clear,
                  icon: const Icon(Symbols.close_rounded),
                ),
        );
        // A field clips what is too long for it: at rest it ends in "…".
        final resting = !_focus.hasFocus && _text.text.isNotEmpty;
        return Stack(
          children: [
            TextField(
              controller: _text,
              focusNode: _focus,
              autofocus: widget.autofocus,
              // Names, which it would turn into other words.
              autocorrect: false,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: resting
                  ? style.copyWith(color: c.fg.withValues(alpha: 0))
                  : style,
              decoration: decoration,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              // Or the keyboard is back up as one comes back from what was
              // found.
              onTapOutside: (_) => _focus.unfocus(),
            ),
            if (resting)
              Positioned.fill(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: InputDecorator(
                      expands: true,
                      decoration: decoration.copyWith(
                        filled: false,
                        prefixIcon: const SizedBox.shrink(),
                        suffixIcon: const SizedBox.shrink(),
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RichText(
                          text: TextSpan(text: _text.text, style: style),
                          textScaler: MediaQuery.textScalerOf(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
