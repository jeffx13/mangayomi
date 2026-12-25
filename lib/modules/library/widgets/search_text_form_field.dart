import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

class SeachFormTextField extends StatelessWidget {
  final Function(String)? onChanged;
  final VoidCallback onPressed;
  final VoidCallback onSuffixPressed;
  final TextEditingController controller;
  final Function(String)? onFieldSubmitted;
  final bool autofocus;
  final FocusNode? focusNode;
  const SeachFormTextField({
    super.key,
    required this.onChanged,
    required this.onPressed,
    required this.controller,
    this.onFieldSubmitted,
    required this.onSuffixPressed,
    this.autofocus = true,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return Flexible(
      child: ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) => TextFormField(
          autofocus: autofocus,
          focusNode: focusNode,
          controller: controller,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.search,
          // Titles are names, which it turns into other words.
          autocorrect: false,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          // Or the keyboard is back up as one comes back from what was found.
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: InputDecoration(
            isDense: true,
            // Large text needs the bar's whole height.
            contentPadding: EdgeInsets.zero,
            hintText: l10n.search,
            filled: true,
            fillColor: Colors.transparent,
            prefixIcon: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onPressed,
              icon: const BackButtonIcon(),
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .clearButtonTooltip,
                    onPressed: onSuffixPressed,
                    icon: const Icon(Symbols.clear_rounded, fill: 1),
                  ),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide.none,
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide.none,
            ),
            border: const OutlineInputBorder(borderSide: BorderSide.none),
          ),
        ),
      ),
    );
  }
}
