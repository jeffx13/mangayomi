import 'dart:convert';
import 'dart:math';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:mangayomi/eval/lnreader/cheerio_functions.dart';
import 'package:mangayomi/utils/extensions/dom_extensions.dart';
import 'package:pseudom/pseudom.dart' as pseudom;

/// LNReader's cheerio: the page stays in Dart, JavaScript names a node by number.
class JsCheerio {
  final JavascriptRuntime runtime;
  final List<Node> _nodes = [];
  final Map<Node, int> _numbers = Map.identity();
  final Map<String, pseudom.SelectorGroups?> _selectors = {};

  JsCheerio(this.runtime);

  void init() {
    runtime.onMessage(
      'cheerio',
      (dynamic call) => jsonEncode(_answer(call as List)),
    );
    runtime.evaluate(cheerioFunctions);
  }

  void dispose() {
    _nodes.clear();
    _numbers.clear();
    _selectors.clear();
  }

  Object? _answer(List call) {
    switch (call) {
      case ['load', final String html, final bool whole]:
        return _tell([whole ? parse(html) : parseFragment(html)]).single;
      case ['parse', final String html]:
        return _tell(parseFragment(html).nodes);
      case ['find', final List among, final String selector]:
        return _tell(_find(_of(among), selector));
      case ['matching', final List among, final String selector]:
        return _tell(_matching(_of(among), selector));
      case [
        'related',
        final List among,
        final String way,
        final Object? until,
        final bool first,
      ]:
        final stop = until == null ? null : _test(until);
        return _tell({
          for (final node in _of(among))
            ...(first
                ? _related(node, way).take(1)
                : _related(
                    node,
                    way,
                  ).takeWhile((n) => !(stop?.call(n) ?? false))),
        });
      case ['closest', final List among, final Object by]:
        final test = _test(by);
        return _tell({
          for (final node in _of(among))
            ...[node, ..._related(node, 'parents')].where(test).take(1),
        });
      case ['ordered', final List among]:
        final wanted = _of(among).toSet();
        return _tell([
          for (final root in {for (final node in wanted) _root(node)})
            ..._inside(root).where(wanted.contains),
        ]);
      case ['kind', final int number]:
        return switch (_nodes[number]) {
          Element(localName: final name && ('script' || 'style')) => [
            name,
            name,
          ],
          Element(:final localName) => ['tag', localName],
          Text() => const ['text'],
          Comment() => const ['comment'],
          DocumentType() => const ['directive', '!doctype'],
          _ => const ['root', 'root'],
        };
      case ['data', final int number]:
        return switch (_nodes[number]) {
          Text(:final data) => data,
          Comment(:final data) => data,
          _ => null,
        };
      case ['text', final List among]:
        return _of(among).map(_text).join();
      case ['setText', final List among, final String text]:
        for (final node in _of(among)) {
          node.text = text;
        }
      case ['inner', final int number]:
        return switch (_nodes[number]) {
          Text() || Comment() => null,
          Element(:final innerHtml) => innerHtml,
          final root => root.nodes.map(_outer).join(),
        };
      case ['outer', final List among]:
        return _of(among).map(_outer).join();
      case ['attributes', final int number]:
        return _nodes[number].attributes.map(
          (name, value) => MapEntry('$name', value),
        );
      case ['attribute', final int number, final String name]:
        return _nodes[number].attributes[_name(_nodes[number], name)];
      case [
        'setAttribute',
        final List among,
        final String name,
        final String? value,
      ]:
        for (final node in _of(among)) {
          if (value == null) {
            node.attributes.remove(_name(node, name));
          } else {
            node.attributes[_name(node, name)] = value;
          }
        }
      case [
        'insert',
        final int number,
        final String place,
        final List content,
        final bool copy,
      ]:
        _insert(_nodes[number], place, content, copy: copy);
      case ['remove', final List among]:
        for (final node in _of(among)) {
          node.remove();
        }
      case ['empty', final List among]:
        for (final node in _of(among)) {
          node.nodes.clear();
        }
      case ['copy', final List among]:
        return _tell(_of(among).map((node) => node.clone(true)));
      default:
        throw ArgumentError.value(call.first, 'call');
    }
    return null;
  }

  List<Node> _of(List numbers) => [
    for (final number in numbers) _nodes[number as int],
  ];

  List<int> _tell(Iterable<Node> nodes) => [
    for (final node in nodes)
      _numbers.putIfAbsent(node, () {
        _nodes.add(node);
        return _nodes.length - 1;
      }),
  ];

  /// [selector] read once; null where it can't be. jQuery's `:contains()`
  /// minds the case, jsoup's, which the other sources mean by it, does not.
  pseudom.SelectorGroups? _read(String selector) => _selectors.putIfAbsent(
    selector,
    () => parseSelector(
      selector
          .replaceAll(':contains(', ':containsWholeText(')
          .replaceAll(':icontains(', ':contains('),
    ),
  );

  /// jQuery's own pseudo-classes, which count among what matched so far, and
  /// so can't be asked of one element: `li:first a`, `tr:eq(2)`.
  static final _position = RegExp(
    r':(first|last|even|odd|eq|gt|lt)(?:\(\s*(-?\d+)\s*\))?(?![\w(-])',
  );

  Iterable<Element> _find(Iterable<Node> among, String selector) {
    final position = _position.firstMatch(selector);
    if (position == null) {
      final read = _read(selector);
      return {
        if (read != null)
          for (final node in among) ...read.select(node),
      };
    }
    final parts = pseudom.splitList(selector);
    if (parts.length > 1) {
      return {for (final part in parts) ..._find(among, part.trim())};
    }
    final before = selector.substring(0, position.start);
    final picked = _pick(
      _find(
        among,
        RegExp(r'(^|[\s>+~])$').hasMatch(before) ? '$before*' : before,
      ),
      position,
    );
    final rest = selector.substring(position.end);
    if (rest.isEmpty) return picked;
    return RegExp(r'^[\s>]').hasMatch(rest)
        ? _find(picked, rest.trim())
        : _matching(picked, rest);
  }

  Iterable<Element> _matching(Iterable<Node> among, String selector) {
    final elements = among.whereType<Element>();
    final position = _position.firstMatch(selector);
    if (position == null) {
      final read = _read(selector);
      return read == null ? const [] : elements.where(read.matches);
    }
    final before = selector.substring(0, position.start);
    final rest = selector.substring(position.end);
    final picked = _pick(
      before.isEmpty ? elements : _matching(elements, before),
      position,
    );
    return rest.isEmpty ? picked : _matching(picked, rest);
  }

  static List<Element> _pick(Iterable<Element> found, RegExpMatch position) {
    final all = found.toList();
    final number = int.parse(position[2] ?? '0');
    final at = number < 0 ? max(0, all.length + number) : number;
    return switch (position[1]) {
      'first' => all.take(1).toList(),
      'last' => [if (all.isNotEmpty) all.last],
      'even' => [for (var i = 0; i < all.length; i += 2) all[i]],
      'odd' => [for (var i = 1; i < all.length; i += 2) all[i]],
      'eq' => all.skip(at).take(1).toList(),
      'gt' => all.skip(at + 1).toList(),
      _ => all.take(at).toList(),
    };
  }

  /// Whether a node is one that [by] means: a selector, or nodes' numbers.
  bool Function(Node) _test(Object by) {
    if (by is List) return _of(by).toSet().contains;
    final read = _read(by as String);
    return (node) => node is Element && (read?.matches(node) ?? false);
  }

  static Iterable<Node> _related(Node node, String way) {
    final beside = node.parentNode?.nodes ?? const <Node>[];
    return switch (way) {
      'contents' => node.nodes,
      'children' => node.nodes.whereType<Element>(),
      'parentNode' => [?node.parentNode],
      'parents' => _above(node),
      'siblings' => beside.whereType<Element>().where((n) => n != node),
      'nextSibling' => beside.skipWhile((n) => n != node).skip(1).take(1),
      'nextAll' =>
        beside.skipWhile((n) => n != node).skip(1).whereType<Element>(),
      'previousSibling' => [?beside.takeWhile((n) => n != node).lastOrNull],
      'prevAll' =>
        beside
            .takeWhile((n) => n != node)
            .whereType<Element>()
            .toList()
            .reversed,
      _ => throw ArgumentError.value(way, 'way'),
    };
  }

  static Iterable<Element> _above(Node node) sync* {
    for (var up = node.parent; up != null; up = up.parent) {
      yield up;
    }
  }

  static Node _root(Node node) {
    var root = node;
    while (root.parentNode != null) {
      root = root.parentNode!;
    }
    return root;
  }

  static Iterable<Node> _inside(Node node) sync* {
    yield node;
    for (final child in node.nodes) {
      yield* _inside(child);
    }
  }

  static String _text(Node node) => switch (node) {
    Text(:final data) => data,
    Element(:final text) => text,
    Comment() => '',
    _ => node.nodes.map(_text).join(),
  };

  static String _outer(Node node) => switch (node) {
    Element(:final outerHtml) => outerHtml,
    Document(:final outerHtml) => outerHtml,
    _ => (DocumentFragment()..append(node.clone(true))).outerHtml,
  };

  /// [name] as [node] keeps it: one with a prefix (`xlink:href`) is no string
  /// there.
  static Object _name(Node node, String name) => name.contains(':')
      ? node.attributes.keys.firstWhere(
          (key) => '$key' == name,
          orElse: () => name,
        )
      : name;

  /// Puts [content], HTML or nodes' numbers, at [target]'s [place], named as
  /// cheerio's function for it.
  void _insert(Node target, String place, List content, {required bool copy}) {
    final inside = place == 'append' || place == 'prepend';
    final into = inside ? target : target.parentNode;
    if (into == null) return;
    final nodes = [
      for (final item in content)
        if (item is String)
          ...parseFragment(
            item,
            container: into is Element ? into.localName! : 'div',
          ).nodes
        else if (copy)
          _nodes[item as int].clone(true)
        else
          _nodes[item as int],
    ];
    for (final node in nodes) {
      if (node != target) node.remove();
    }
    final next = switch (place) {
      'append' => null,
      'prepend' => into.firstChild,
      'after' => _related(target, 'nextSibling').firstOrNull,
      _ => target,
    };
    for (final node in nodes) {
      if (node != target) into.insertBefore(node, next);
    }
    if (place == 'replaceWith' && !nodes.contains(target)) target.remove();
  }
}
