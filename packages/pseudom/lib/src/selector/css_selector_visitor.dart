import 'package:antlr4/antlr4.dart';
import 'package:pseudom/src/csslib/CSSParser.dart';
import 'package:pseudom/src/csslib/CSSParserBaseVisitor.dart';
import 'package:pseudom/src/selector/attribute_matcher.dart';
import 'package:pseudom/src/selector/attribute_selector.dart';
import 'package:pseudom/src/selector/pseudo_selector.dart';
import 'package:pseudom/src/selector/selector.dart';
import 'package:pseudom/src/selector/selector_combinator.dart';
import 'package:pseudom/src/util/trim.dart';

final _escape = RegExp(
  r'\\(?:([0-9a-fA-F]{1,6})(?:\r\n|[ \t\n\f\r])?|(\r\n|[\s\S]))',
);

/// [text] with its CSS escapes undone: `\:` is `:`, `\31 ` is `1`, and a
/// backslash before a line break only continues a string.
String unescapeCss(String text) => !text.contains('\\')
    ? text
    : text.replaceAllMapped(_escape, (m) {
        final hex = m[1];
        if (hex == null) {
          return const ['\n', '\r\n', '\r', '\f'].contains(m[2]) ? '' : m[2]!;
        }
        final code = int.parse(hex, radix: 16);
        return code == 0 ||
                code > 0x10FFFF ||
                (code >= 0xD800 && code <= 0xDFFF)
            ? '\uFFFD'
            : String.fromCharCode(code);
      });

class CSSSelectorVisitor extends CSSParserBaseVisitor {
  final List<Selector> selectors = [];
  Selector selector = Selector();

  @override
  visitSimpleSelectorSequence(SimpleSelectorSequenceContext ctx) {
    final id = ctx.Hash(0);
    if (id != null) {
      selector.id = unescapeCss(trimLeft(id.text!, '#'));
    }
    final res = super.visitSimpleSelectorSequence(ctx);
    selectors.add(selector);
    return res;
  }

  @override
  visitCombinator(CombinatorContext ctx) {
    selector = Selector();

    if (ctx.Plus() != null) {
      selector.combinator = SelectorCombinator.nextSibling;
    } else if (ctx.Greater() != null) {
      selector.combinator = SelectorCombinator.child;
    } else if (ctx.Tilde() != null) {
      selector.combinator = SelectorCombinator.subsequentSibling;
    } else {
      selector.combinator = SelectorCombinator.descendant;
    }

    return super.visitCombinator(ctx);
  }

  @override
  visitTypeSelector(TypeSelectorContext ctx) {
    selector.tagName = ctx.text;
  }

  @override
  visitClassName(ClassNameContext ctx) {
    selector.attributeSelectors.add(
      AttributeSelector(
        "class",
        AttributeMatcher.includes,
        unescapeCss(ctx.ident()!.text),
      ),
    );
  }

  @override
  visitAttrib(AttribContext ctx) {
    final attr = unescapeCss(ctx.ident(0)!.text);
    final ident = ctx.ident(1)?.text;
    final string = ctx.String_()?.text;
    // a string loses its own quotes only, so a quote it escapes stays
    final value = ident != null
        ? unescapeCss(ident)
        : string == null
            ? null
            : unescapeCss(string.substring(1, string.length - 1));
    AttributeMatcher am = AttributeMatcher.exists;
    if (value != null) {
      if (ctx.PrefixMatch() != null) {
        am = AttributeMatcher.prefix;
      } else if (ctx.SuffixMatch() != null) {
        am = AttributeMatcher.suffix;
      } else if (ctx.SubstringMatch() != null) {
        am = AttributeMatcher.substring;
      } else if (ctx.Includes() != null) {
        am = AttributeMatcher.includes;
      } else if (ctx.DashMatch() != null) {
        am = AttributeMatcher.dash;
      } else {
        am = AttributeMatcher.exact;
      }
    }
    selector.attributeSelectors.add(AttributeSelector(attr, am, value));
  }

  @override
  visitPseudo(PseudoContext ctx) {
    final fnPseudoCtx = ctx.functionalPseudo();
    if (fnPseudoCtx != null) {
      return super.visitPseudo(ctx);
    } else {
      selector.pseudoSelectors.add(PseudoSelector(ctx.ident()!.text, null));
    }
  }

  @override
  visitFunctionalPseudo(FunctionalPseudoContext ctx) {
    String type = ctx.Function_()!.text!;
    type = type.substring(0, type.length - 1);
    selector.pseudoSelectors.add(
      PseudoSelector(
        type,
        trim(trim((ctx.expression() ?? ctx.selector())?.text, '"'), "'"),
      ),
    );
  }

  @override
  visit(ParseTree tree) {
    super.visit(tree);
    return selector;
  }
}
