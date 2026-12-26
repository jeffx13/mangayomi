import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Handed on when left or closed. A stored [secret] shows as dots with its last
/// four characters until it is tapped or revealed.
class LookupField extends StatefulWidget {
  const LookupField({
    super.key,
    required this.label,
    required this.initial,
    required this.onChanged,
    this.hint,
    this.secret = false,
    this.keyboard,
  });

  /// For screen readers; the label over it shows the same.
  final String label;
  final String initial;
  final String? hint;
  final bool secret;

  final TextInputType? keyboard;
  final ValueChanged<String> onChanged;

  @override
  State<LookupField> createState() => _LookupFieldState();
}

class _LookupFieldState extends State<LookupField> {
  late final _field = TextEditingController(text: widget.initial);
  late final _focus = FocusNode()..addListener(_onFocus);
  late bool _hidden = widget.secret;
  late String _saved = widget.initial;
  bool _editing = false;

  void _commit() {
    if (_field.text == _saved) return;
    _saved = _field.text;
    widget.onChanged(_saved);
  }

  void _onFocus() {
    if (_focus.hasFocus) return;
    _commit();
    if (mounted) setState(() => _editing = false);
  }

  void _edit() {
    setState(() => _editing = true);
    _field.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _field.text.length,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _commit();
    _focus.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final masked =
        widget.secret && _hidden && !_editing && _saved.trim().isNotEmpty;
    // A key or an address is mostly pasted.
    final pasted = widget.secret || widget.keyboard == TextInputType.url;
    final eye = widget.secret
        ? IconButton(
            tooltip: _hidden
                ? l10n.book_translator_show_key
                : l10n.book_translator_hide_key,
            icon: Icon(
              _hidden
                  ? Symbols.visibility_rounded
                  : Symbols.visibility_off_rounded,
            ),
            onPressed: () => setState(() => _hidden = !_hidden),
          )
        : null;
    if (masked) {
      final key = _saved.trim();
      final end = key.length < 8 ? '' : key.substring(key.length - 4);
      return Material(
        type: MaterialType.transparency,
        child: ListTile(
          title: Text(
            '${'•' * 10}$end',
            semanticsLabel: '${widget.label} $end',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: eye,
          minTileHeight: context.shiori.density.rowHeight,
          onTap: _edit,
        ),
      );
    }
    final plain = InputDecoration(hintText: widget.hint ?? widget.label);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: Row(
        spacing: ShioriSpace.s8,
        children: [
          Expanded(
            child: Semantics(
              label: widget.label,
              child: TextField(
                controller: _field,
                focusNode: _focus,
                obscureText: _hidden,
                autocorrect: false,
                enableSuggestions: false,
                keyboardType: widget.keyboard,
                onTap: () => _editing = true,
                onSubmitted: (_) => _commit(),
                decoration: pasted
                    ? pasteDecoration(
                        plain,
                        _field,
                        onPasted: (_) {
                          setState(() {});
                          _commit();
                        },
                      )
                    : plain,
              ),
            ),
          ),
          ?eye,
        ],
      ),
    );
  }
}
