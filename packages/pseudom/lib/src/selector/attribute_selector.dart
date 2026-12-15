import 'package:pseudom/src/selector/attribute_matcher.dart';

class AttributeSelector {
  final String attribute;
  final AttributeMatcher attributeMatcher;
  final String? value;

  AttributeSelector(
    this.attribute,
    this.attributeMatcher,
    this.value, {
    this.ignoreCase,
    this.anyNamespace = false,
  });

  /// Whether the value matches in any ASCII case: true for `[a="b" i]`,
  /// false for `s`, and null for HTML's rule, which depends on the attribute.
  final bool? ignoreCase;

  /// Whether the attribute may be in any namespace, as `[*|href]` asks.
  final bool anyNamespace;

  late final String lowerAttribute = attribute.toLowerCase();

  @override
  String toString() {
    return "attribute=$attribute,attributeMatcher=$attributeMatcher,value=$value";
  }
}
