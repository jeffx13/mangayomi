import 'package:html/dom.dart';

/// No element or text inside, comments aside, as CSS defines it.
bool empty(Element element, String? args) {
  return !element.nodes.any(
    (node) => node is Element || (node is Text && node.data.isNotEmpty),
  );
}

bool first(Element element, String? args) {
  return element.previousElementSibling == null;
}

bool last(Element element, String? args) {
  return element.nextElementSibling == null;
}

bool contains(Element element, String? args) {
  final text = args ?? '';
  return element.nodes.whereType<Text>().any((e) => e.data.contains(text));
}

bool icontains(Element element, String? args) {
  final text = args?.toLowerCase() ?? '';
  return element.nodes.whereType<Text>().any(
        (e) => e.data.toLowerCase().contains(text),
      );
}
