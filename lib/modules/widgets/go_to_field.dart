import 'package:flutter/services.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Under a sheet's title: a number to type and the button that goes there.
/// [read] says what the typed words mean, null while they name no place.
class GoToField<T extends Object> extends StatefulWidget {
  const GoToField({
    super.key,
    required this.read,
    required this.onGo,
    this.label,
    this.suffix,
    this.above,
    this.keyboard = TextInputType.number,
    this.only,
  });

  final T? Function(String typed) read;
  final ValueChanged<T> onGo;
  final String? label, suffix;

  /// A choice of what the number counts.
  final Widget? above;
  final TextInputType keyboard;

  /// The characters that can be typed; any, where null.
  final RegExp? only;

  @override
  State<GoToField<T>> createState() => _GoToFieldState<T>();
}

class _GoToFieldState<T extends Object> extends State<GoToField<T>> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _go() {
    if (widget.read(_field.text.trim()) case final place?) widget.onGo(place);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ShioriSpace.s16,
      ShioriSpace.s8,
      ShioriSpace.s16,
      ShioriSpace.s16,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s12,
      children: [
        ?widget.above,
        TextField(
          controller: _field,
          autofocus: true,
          // A phone's number pad has no key to send it: the button does.
          keyboardType: widget.keyboard,
          inputFormatters: [
            if (widget.only case final only?)
              FilteringTextInputFormatter.allow(only),
          ],
          textInputAction: TextInputAction.go,
          decoration: InputDecoration(
            // Held left to right, or a right-to-left language reads a range
            // backwards.
            labelText: widget.label == null
                ? null
                : '\u2066${widget.label}\u2069',
            suffixText: widget.suffix,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _go(),
        ),
        ShioriButton(
          label: context.l10n.go,
          expand: true,
          onPressed: widget.read(_field.text.trim()) == null ? null : _go,
        ),
      ],
    ),
  );
}
