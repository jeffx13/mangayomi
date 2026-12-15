import 'package:antlr4/antlr4.dart';
import 'package:pseudom/src/csslib/CSSParser.dart';
import 'package:pseudom/src/csslib/CSSParserBaseVisitor.dart';
import 'package:pseudom/src/selector/attribute_matcher.dart';
import 'package:pseudom/src/selector/attribute_selector.dart';
import 'package:pseudom/src/selector/pseudo_selector.dart';
import 'package:pseudom/src/selector/selector.dart';
import 'package:pseudom/src/selector/selector_combinator.dart';
import 'package:pseudom/src/util/arguments.dart';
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

/// The namespace a prefix asks for: `*|` any, `|` none; a selector cannot
/// declare one, so any other prefix is refused, as browsers refuse it.
bool _anyNamespace(TypeNamespacePrefixContext prefix) {
  final text = prefix.text;
  if (text == '*|') {
    return true;
  }
  if (text == '|') {
    return false;
  }
  throw FormatException('Undeclared namespace in selector', text);
}

/// An id selector's name, which cannot start with a digit.
final _badId = RegExp(r'^(?:-?\d|-?$)');

class CSSSelectorVisitor extends CSSParserBaseVisitor {
  final List<Selector> selectors = [];
  Selector selector = Selector();

  @override
  visitSimpleSelectorSequence(SimpleSelectorSequenceContext ctx) {
    for (final hash in ctx.Hashs()) {
      final name = trimLeft(hash.text!, '#');
      if (_badId.hasMatch(name)) {
        throw FormatException('Not an id selector', hash.text);
      }
      selector.ids.add(unescapeCss(name));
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
    final prefix = ctx.typeNamespacePrefix();
    // An HTML document's elements all have a namespace.
    if (prefix != null && !_anyNamespace(prefix)) {
      selector.impossible = true;
    }
    selector.tagName = unescapeCss(ctx.elementName()!.text);
  }

  @override
  visitUniversal(UniversalContext ctx) {
    final prefix = ctx.typeNamespacePrefix();
    if (prefix != null && !_anyNamespace(prefix)) {
      selector.impossible = true;
    }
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
    var attr = unescapeCss(ctx.ident(0)!.text);
    bool? ignoreCase;
    for (final (mark, ignore) in const [
      (ignoreCaseMark, true),
      (exactCaseMark, false),
    ]) {
      if (attr.startsWith(mark)) {
        attr = attr.substring(mark.length);
        ignoreCase = ignore;
      }
    }
    final prefix = ctx.typeNamespacePrefix();
    final anyNamespace = prefix != null && _anyNamespace(prefix);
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
    selector.attributeSelectors.add(
      AttributeSelector(
        attr,
        am,
        value,
        ignoreCase: ignoreCase,
        anyNamespace: anyNamespace,
      ),
    );
  }

  @override
  visitPseudo(PseudoContext ctx) {
    final element = ctx.text.startsWith('::');
    if (ctx.functionalPseudo() != null) {
      if (element) {
        throw FormatException('Unsupported pseudo-element', ctx.text);
      }
      return super.visitPseudo(ctx);
    }
    selector.pseudoSelectors.add(
      PseudoSelector(
        unescapeCss(ctx.ident()!.text),
        null,
        pseudoElement: element,
      ),
    );
  }

  @override
  visitFunctionalPseudo(FunctionalPseudoContext ctx) {
    String type = ctx.Function_()!.text!;
    type = type.substring(0, type.length - 1);
    final text = (ctx.expression() ?? ctx.selector())?.text;
    selector.pseudoSelectors.add(
      PseudoSelector(
        unescapeCss(type),
        text == null ? null : decodeArgument(text).trim(),
        functional: true,
      ),
    );
  }

  @override
  visit(ParseTree tree) {
    super.visit(tree);
    return selector;
  }
}
