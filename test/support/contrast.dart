// For tests that check that words can be read where they stand.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The color under [element]: every fill behind it, up to the first solid one.
Color _groundOf(Element element) {
  final fills = <Color>[];
  element.visitAncestorElements((e) {
    final color = switch (e.widget) {
      Material(:final color) => color,
      ColoredBox(:final color) => color,
      DecoratedBox(decoration: BoxDecoration(:final color)) => color,
      DecoratedBox(decoration: ShapeDecoration(:final color)) => color,
      _ => null,
    };
    if (color != null && color.a > 0) fills.add(color);
    return color == null || color.a < 1;
  });
  return fills.reversed.reduce((under, over) => Color.alphaBlend(over, under));
}

/// The words under [within] that stand out from their ground by less than
/// 4.5:1, icons by less than 3:1, each with its contrast.
List<String> unreadable(Finder within) {
  final found = <String>[];
  final texts = find.descendant(of: within, matching: find.byType(RichText));
  expect(texts, findsWidgets);
  for (final element in texts.evaluate()) {
    final icon = element.findAncestorWidgetOfExactType<Icon>() != null;
    final ground = _groundOf(element);
    void check(InlineSpan span, Color? color) {
      color = span.style?.color ?? color;
      if (span is! TextSpan) return;
      if (span.text?.trim() case final text? when text.isNotEmpty) {
        final contrast = ShioriColors.contrast(
          Color.alphaBlend(color!, ground),
          ground,
        );
        if (contrast < (icon ? 3 : 4.5)) {
          found.add(
            '${icon ? 'icon ${text.runes.first.toRadixString(16)}' : text}: '
            '${contrast.toStringAsFixed(2)}',
          );
        }
      }
      span.children?.forEach((child) => check(child, color));
    }

    check((element.widget as RichText).text, null);
  }
  return found;
}
