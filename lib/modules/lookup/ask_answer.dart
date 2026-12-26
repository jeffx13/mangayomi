import 'package:collection/collection.dart';
import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:material_ui/material_ui.dart';

typedef AnswerLine = ({String marker, List<({String text, bool bold})> runs});

final _heading = RegExp(r'^\s*#{1,6}\s+');

final _bullet = RegExp(r'^\s*[-*•]\s+');

final _numbered = RegExp(r'^\s*(\d{1,2}[.)])\s+');

final _bold = RegExp(r'\*\*(.+?)\*\*|__(.+?)__');

// Italics and code are not drawn, so their marks go.
final _plain = RegExp(
  r'(?<![\w*])\*(?![\s*])([^*]+?)(?<![\s*])\*(?![\w*])|`([^`]+)`',
);

/// Of its Markdown only bold and lists are drawn; a heading is a bold line.
List<AnswerLine> answerLines(String answer) {
  final lines = <AnswerLine>[];
  for (var line in answer.trim().split('\n')) {
    line = line.trimRight();
    if (line.isEmpty) {
      if (lines.lastOrNull?.runs.isNotEmpty ?? false) {
        lines.add((marker: '', runs: const []));
      }
      continue;
    }
    var marker = '';
    var heading = false;
    if (_heading.firstMatch(line) case final m?) {
      heading = true;
      line = line.substring(m.end);
    } else if (_bullet.firstMatch(line) case final m?) {
      marker = '•';
      line = line.substring(m.end);
    } else if (_numbered.firstMatch(line) case final m?) {
      marker = m[1]!;
      line = line.substring(m.end);
    }
    line = line.replaceAllMapped(_plain, (m) => m[1] ?? m[2]!);
    final runs = <({String text, bool bold})>[];
    var at = 0;
    for (final m in _bold.allMatches(line)) {
      if (m.start > at) {
        runs.add((text: line.substring(at, m.start), bold: heading));
      }
      runs.add((text: m[1] ?? m[2]!, bold: true));
      at = m.end;
    }
    if (at < line.length) {
      runs.add((text: line.substring(at), bold: heading));
    }
    lines.add((marker: marker, runs: runs));
  }
  return lines;
}

/// Without its Markdown, to copy or keep.
String plainAnswer(String answer) => [
  for (final line in answerLines(answer))
    [
      if (line.marker.isNotEmpty) line.marker,
      line.runs.map((r) => r.text).join(),
    ].join(' '),
].join('\n');

/// The words alone, to be said.
String spokenAnswer(String answer) => [
  for (final line in answerLines(answer))
    if (line.runs.isNotEmpty) line.runs.map((r) => r.text).join(),
].join('\n');

/// An answer, to be selected as one text.
class AskAnswer extends StatefulWidget {
  const AskAnswer(this.text, {super.key});
  final String text;

  @override
  State<AskAnswer> createState() => _AskAnswerState();
}

class _AskAnswerState extends State<AskAnswer> {
  final _lines = _Lines();

  @override
  void dispose() {
    _lines.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    final indent = MediaQuery.textScalerOf(context).scale(18);
    return InOwnDirection(
      widget.text,
      child: SelectionArea(
        child: SelectionContainer(
          delegate: _lines,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final line in answerLines(widget.text))
                if (line.runs.isEmpty)
                  const SizedBox(height: 8)
                else
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: line.marker.isEmpty ? 0 : 3,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (line.marker.isNotEmpty)
                          SelectionContainer.disabled(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minWidth: indent),
                              child: Text('${line.marker} ', style: style),
                            ),
                          ),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                for (final run in line.runs)
                                  TextSpan(
                                    text: run.text,
                                    style: run.bold
                                        ? const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          )
                                        : null,
                                  ),
                              ],
                            ),
                            style: style,
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flutter runs the selected lines together when copying.
class _Lines extends StaticSelectionContainerDelegate {
  @override
  SelectedContent? getSelectedContent() {
    final lines = [
      for (final line in selectables) ?line.getSelectedContent()?.plainText,
    ];
    return lines.isEmpty ? null : SelectedContent(plainText: lines.join('\n'));
  }
}
