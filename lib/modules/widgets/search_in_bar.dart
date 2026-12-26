import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// The head of a page while it is searched: back, then the field of Browse.
/// One of the [AppBar.actions], whose room it takes.
class SearchInBar extends StatelessWidget {
  const SearchInBar({
    super.key,
    required this.controller,
    required this.onBack,
    this.onChanged,
    this.onSubmitted,
    this.onCleared,
    this.hint,
    this.focusNode,
    this.autofocus = true,
    this.alone = false,
  });

  final TextEditingController controller;
  final VoidCallback onBack;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The cross emptied the field.
  final VoidCallback? onCleared;
  final String? hint;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Nothing follows it, so it ends at the page's margin.
  final bool alone;

  @override
  Widget build(BuildContext context) => Flexible(
    child: Padding(
      padding: EdgeInsetsDirectional.only(
        start: ShioriSpace.s4,
        end: alone ? ShioriSpace.s16 : ShioriSpace.s4,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: onBack,
            icon: const BackButtonIcon(),
          ),
          Expanded(
            child: ShioriSearchField(
              hint: hint ?? context.l10n.search,
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              onCleared: onCleared,
            ),
          ),
        ],
      ),
    ),
  );
}
