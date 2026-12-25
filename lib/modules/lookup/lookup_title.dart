import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:material_ui/material_ui.dart';

/// A word at its full size however long, broken between syllables, or the start
/// of a [passage].
class LookupTitle extends StatelessWidget {
  const LookupTitle(
    this.text, {
    super.key,
    this.passage = false,
    this.whole = false,
  });

  final String text;
  final bool passage;

  /// Shows a word that takes more than three lines to its end.
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    if (passage) {
      return Text(
        text.replaceAll(RegExp(r'\s+'), ' '),
        textDirection: directionOf(text),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.bodyLarge!.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
      );
    }
    final style = theme.titleLarge!.copyWith(height: 1.2);
    return LayoutBuilder(
      builder: (context, box) {
        final painter = TextPainter(
          textScaler: MediaQuery.textScalerOf(context),
          textDirection: directionOf(text),
          maxLines: 1,
        );
        bool fits(String line) {
          painter
            ..text = TextSpan(text: line, style: style)
            ..layout();
          return painter.width <= box.maxWidth;
        }

        final shown = hyphenated(text, fits);
        painter.dispose();
        return Text(
          shown,
          semanticsLabel: text,
          textDirection: directionOf(text),
          maxLines: whole ? null : 3,
          overflow: whole ? null : TextOverflow.ellipsis,
          style: style,
        );
      },
    );
  }
}

final _letters = RegExp(
  r"[\p{Script=Latin}\p{Script=Cyrillic}\p{Script=Greek}'’]+",
  unicode: true,
);

const _vowels =
    'aeiouyàáâãäåæèéêëìíîïòóôõöøœùúûüýÿ'
    'аеёиоуыэюяіїє'
    'αεηιουωάέήίόύώ';

/// Consonants that can start a syllable together.
final _onset = RegExp(
  '(?:s(?:ch|cl|cr|pl|pr|tr)|[st]hr|[bcfgkps]l|[bcdfgkptv]r|[cgpstw]h|'
  's[ckmnpqtw])\$',
  caseSensitive: false,
);

/// Adds a hyphen to each word wider than a line ([fits]): between syllables
/// where the vowels tell them, else as late as it fits.
String hyphenated(
  String text,
  bool Function(String line) fits,
) => text.splitMapJoin(
  _letters,
  onMatch: (m) {
    var rest = m[0]!;
    if (fits(rest)) return rest;
    final lines = <String>[];
    while (rest.length > 5 && !fits(rest)) {
      var most = rest.length - 3;
      while (most > 2 && !fits('${rest.substring(0, most)}-')) {
        most--;
      }
      bool vowel(int i) => _vowels.contains(rest[i].toLowerCase());
      var at = most;
      for (var i = most; i > 2 && i > most - 5; i--) {
        if (vowel(i) || !vowel(i + 1)) continue;
        final start = _onset.firstMatch(rest.substring(0, i + 1))?.start ?? i;
        // What stands before it has to be a syllable too.
        if (start < 2 || !Iterable<int>.generate(start).any(vowel)) continue;
        at = start;
        break;
      }
      lines.add('${rest.substring(0, at)}-');
      rest = rest.substring(at);
    }
    return [...lines, rest].join();
  },
);
