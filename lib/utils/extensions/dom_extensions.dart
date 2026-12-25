import 'package:html/dom.dart';
import 'package:pseudom/pseudom.dart' as pseudom;
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:xpath_selector_html_parser/xpath_selector_html_parser.dart';

void _initPseudoSelector() {
  String getWholeText(Element element) {
    return element.nodes.map((node) {
      if (node is Text) return node.text;
      if (node is Element) return getWholeText(node);
      return '';
    }).join();
  }

  String getWholeOwnText(Element element) {
    return element.nodes.whereType<Text>().map((t) => t.text).join();
  }

  bool contains(Element element, String? args) {
    final text = args ?? '';
    return element.text.toLowerCase().contains(text.toLowerCase());
  }

  bool containsOwn(Element element, String? args) {
    final text = args ?? '';
    final ownText = element.nodes.whereType<Text>().map((t) => t.text).join();
    return ownText.toLowerCase().contains(text.toLowerCase());
  }

  bool matches(Element element, String? args) {
    if (args == null) return false;
    try {
      final reg = RegExp(args, caseSensitive: false);
      return reg.hasMatch(element.text);
    } catch (e) {
      return false;
    }
  }

  bool containsData(Element element, String? args) {
    final data = args ?? '';
    // For script and style elements
    if (element.localName == 'script' || element.localName == 'style') {
      return element.text.toLowerCase().contains(data.toLowerCase());
    }
    return false;
  }

  bool containsWholeText(Element element, String? args) {
    final text = args ?? '';
    return getWholeText(element).contains(text);
  }

  bool containsWholeOwnText(Element element, String? args) {
    final text = args ?? '';
    return getWholeOwnText(element).contains(text);
  }

  bool matchesWholeText(Element element, String? args) {
    if (args == null) return false;
    try {
      final reg = RegExp(args);
      return reg.hasMatch(getWholeText(element));
    } catch (e) {
      return false;
    }
  }

  bool matchesWholeOwnText(Element element, String? args) {
    if (args == null) return false;
    try {
      final reg = RegExp(args);
      return reg.hasMatch(getWholeOwnText(element));
    } catch (e) {
      return false;
    }
  }

  bool lt(Element element, String? args) {
    if (args == null) return false;
    final n = int.tryParse(args);
    if (n == null) return false;
    final parent = element.parent;
    if (parent == null) return false;
    final index = parent.children.indexOf(element);
    return index < n;
  }

  bool gt(Element element, String? args) {
    if (args == null) return false;
    final n = int.tryParse(args);
    if (n == null) return false;
    final parent = element.parent;
    if (parent == null) return false;
    final index = parent.children.indexOf(element);
    return index > n;
  }

  bool eq(Element element, String? args) {
    if (args == null) return false;
    final n = int.tryParse(args);
    if (n == null) return false;
    final parent = element.parent;
    if (parent == null) return false;
    final index = parent.children.indexOf(element);
    return index == n;
  }

  pseudom.PseudoSelector.handlers['contains'] = contains;
  pseudom.PseudoSelector.handlers['containsOwn'] = containsOwn;
  pseudom.PseudoSelector.handlers['containsData'] = containsData;
  pseudom.PseudoSelector.handlers['containsWholeText'] = containsWholeText;
  pseudom.PseudoSelector.handlers['containsWholeOwnText'] =
      containsWholeOwnText;
  pseudom.PseudoSelector.handlers['matches'] = matches;
  pseudom.PseudoSelector.handlers['matchesWholeText'] = matchesWholeText;
  pseudom.PseudoSelector.handlers['matchesWholeOwnText'] = matchesWholeOwnText;
  pseudom.PseudoSelector.handlers['lt'] = lt;
  pseudom.PseudoSelector.handlers['gt'] = gt;
  pseudom.PseudoSelector.handlers['eq'] = eq;
}

/// [selector] read once, for several searches; null where it can't be.
pseudom.SelectorGroups? parseSelector(String selector) {
  try {
    _initPseudoSelector();
    return pseudom.parse(selector);
  } catch (_) {
    return null;
  }
}

extension DocumentExtension on Document? {
  List<Element>? select(String selector) {
    try {
      _initPseudoSelector();
      return pseudom.parse(selector).select(this!).toList();
    } catch (e) {
      return null;
    }
  }

  Element? selectFirst(String selector) {
    try {
      _initPseudoSelector();
      return pseudom.parse(selector).selectFirst(this!);
    } catch (e) {
      return null;
    }
  }

  bool hasAtr(String attribute) {
    return attr(attribute) != null;
  }

  String? xpathFirst(String xpath) {
    final dom = this?.documentElement;
    if (dom == null) return null;
    var htmlXPath = HtmlXPath.node(dom);
    var query = htmlXPath.query(xpath);
    return query.attr;
  }

  List<String> xpath(String xpath) {
    final dom = this?.documentElement;
    if (dom == null) return [];
    var htmlXPath = HtmlXPath.node(dom);
    var query = htmlXPath.query(xpath);
    return query.attrs.whereType<String>().map((e) => e.trim()).toList();
  }

  String? attr(String attribute) {
    try {
      return this?.attributes[attribute];
    } catch (e) {
      return null;
    }
  }
}

extension ElementtExtension on Element {
  List<Element>? select(String selector) {
    try {
      _initPseudoSelector();
      return pseudom.parse(selector).select(this).toList();
    } catch (e) {
      return null;
    }
  }

  String? xpathFirst(String xpath) {
    var htmlXPath = HtmlXPath.node(this);
    var query = htmlXPath.query(xpath);
    return query.attr;
  }

  List<String> xpath(String xpath) {
    var htmlXPath = HtmlXPath.node(this);
    var query = htmlXPath.query(xpath);
    return query.attrs.whereType<String>().map((e) => e.trim()).toList();
  }

  Element? selectFirst(String selector) {
    try {
      _initPseudoSelector();
      return pseudom.parse(selector).selectFirst(this);
    } catch (e) {
      return null;
    }
  }

  String? attr(String attribute) {
    try {
      return attributes[attribute];
    } catch (e) {
      return null;
    }
  }

  bool hasAtr(String attribute) {
    return attr(attribute) != null;
  }

  String? get getSrc {
    try {
      return regSrcMatcher(outerHtml);
    } catch (e) {
      return null;
    }
  }

  String? get getImg {
    try {
      return regImgMatcher(outerHtml);
    } catch (e) {
      return null;
    }
  }

  String? get getHref {
    try {
      return regHrefMatcher(outerHtml);
    } catch (e) {
      return null;
    }
  }

  String? get getDataSrc {
    try {
      return regDataSrcMatcher(outerHtml);
    } catch (e) {
      return null;
    }
  }
}
