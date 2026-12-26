import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/title/widgets/expandable_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';

class ReadMoreWidget extends StatefulWidget {
  const ReadMoreWidget({
    super.key,
    required this.text,
    required this.onChanged,
    this.maxLines = 3,
    this.whenOpen,
  });

  /// Stands under the text while all of it shows.
  final Widget? whenOpen;
  final Function(bool) onChanged;
  final String text;
  final int maxLines;

  @override
  ReadMoreWidgetState createState() => ReadMoreWidgetState();
}

class ReadMoreWidgetState extends State<ReadMoreWidget> {
  var expanded = false;
  @override
  Widget build(BuildContext context) {
    final l10n = l10nLocalizations(context)!;
    return widget.text.isEmpty
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Text(l10n.no_description)],
          )
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
            child: ExpandableText(
              widget.text.trim(),
              maxLines: widget.maxLines,
              expanded: expanded,
              whenOpen: widget.whenOpen,
              animationDuration: ShioriMotion.exitSlow,
              onExpandedChanged: (value) {
                setState(() => expanded = value);
                widget.onChanged(value);
              },
            ),
          );
  }
}
