import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/more/about/providers/release_notes.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// The notes of a release, scrolling within a part of the screen.
class ReleaseNotesView extends StatefulWidget {
  const ReleaseNotesView(this.changelog, {super.key});

  final String changelog;

  @override
  State<ReleaseNotesView> createState() => _ReleaseNotesViewState();
}

class _ReleaseNotesViewState extends State<ReleaseNotesView> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final sections = parseReleaseNotes(widget.changelog);
    final screenHeight = MediaQuery.sizeOf(context).height;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: math.max(96, math.min(260, screenHeight * 0.32)),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: tokens.color.hairline),
          borderRadius: BorderRadius.circular(ShioriShape.card),
        ),
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scroll,
            padding: const EdgeInsets.all(ShioriSpace.s12),
            child: SelectionArea(
              child: sections.isEmpty
                  ? Text(context.l10n.update_no_notes, style: tokens.caption)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ShioriSpace.s12,
                      children: [
                        for (final section in sections)
                          _section(context, section),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _section(BuildContext context, ReleaseNotesSection section) {
    final l10n = context.l10n;
    final title = switch (section.group) {
      ReleaseNotesGroup.features => l10n.update_notes_features,
      ReleaseNotesGroup.fixes => l10n.update_notes_fixes,
      ReleaseNotesGroup.other => l10n.update_notes_other,
      null => section.title,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ShioriSpace.s4,
      children: [
        if (title != null) ShioriGroupLabel(title, maxLines: 2),
        for (final note in section.notes) _note(context, note),
      ],
    );
  }

  Widget _note(BuildContext context, ReleaseNote note) {
    final tokens = context.shiori;
    final style = tokens.text.meta.copyWith(
      color: tokens.color.fg,
      fontWeight: FontWeight.w400,
      height: 1.4,
    );
    final text = Text.rich(_withBold(note.text), style: style);
    if (!note.isBullet) return text;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: note.indent * ShioriSpace.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ShioriSpace.s8,
        children: [
          Text('•', style: style.copyWith(color: tokens.color.fgMuted)),
          Expanded(child: text),
        ],
      ),
    );
  }

  TextSpan _withBold(String text) {
    final parts = text.split('**');
    return TextSpan(
      children: [
        for (var i = 0; i < parts.length; i++)
          if (parts[i].isNotEmpty)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w700)
                  : null,
            ),
      ],
    );
  }
}
