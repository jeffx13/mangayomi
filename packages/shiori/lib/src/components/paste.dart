import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'button.dart';

/// [decoration] with "Paste" at the end of a field for an address or a code,
/// while it is empty and the clipboard holds text. [trailing] follows it.
InputDecoration pasteDecoration(
  InputDecoration decoration,
  TextEditingController controller, {
  ValueChanged<String>? onPasted,
  bool enabled = true,
  Widget? trailing,
}) => decoration.copyWith(
  suffixIcon: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Paste(controller: controller, onPasted: onPasted, enabled: enabled),
      ?trailing,
    ],
  ),
  // No room is kept while there is nothing to paste.
  suffixIconConstraints: const BoxConstraints(minHeight: 48),
);

class _Paste extends StatefulWidget {
  const _Paste({
    required this.controller,
    required this.onPasted,
    required this.enabled,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onPasted;
  final bool enabled;

  @override
  State<_Paste> createState() => _PasteState();
}

class _PasteState extends State<_Paste> {
  late final AppLifecycleListener _lifecycle;
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    // Something may have been copied elsewhere meanwhile.
    _lifecycle = AppLifecycleListener(onResume: _look);
    _look();
  }

  /// Asks only whether there is text: reading it would make iOS ask.
  Future<void> _look() async {
    bool has;
    try {
      has = await Clipboard.hasStrings();
    } on PlatformException {
      has = false;
    }
    if (mounted && has != _hasText) setState(() => _hasText = has);
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text?.trim();
    if (!mounted || text == null || text.isEmpty) return;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onPasted?.call(text);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) => _hasText && widget.controller.text.isEmpty
        ? ShioriButton.quiet(
            label: MaterialLocalizations.of(context).pasteButtonLabel,
            onPressed: widget.enabled ? _paste : null,
          )
        : const SizedBox.shrink(),
  );
}
