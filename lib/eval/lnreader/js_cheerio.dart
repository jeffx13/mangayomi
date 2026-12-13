import 'dart:convert';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:mangayomi/utils/extensions/dom_extensions.dart';

class JsCheerio {
  late JavascriptRuntime runtime;
  final Map<int, Element?> _elements = {};
  int _elementKey = 0;

  JsCheerio(this.runtime);

  void init() {
    runtime.onMessage('load', (dynamic args) {
      final html = args[0];
      final doc = parse(html);
      _elementKey++;
      _elements[_elementKey] = doc.documentElement;
      return _elementKey;
    });

    runtime.onMessage('elements_text', (dynamic args) {
      final keys = (args as List).cast<int>();
      final buffer = StringBuffer();
      for (var i = 0; i < keys.length; i++) {
        final el = _elements[keys[i]];
        if (el != null) {
          if (buffer.isNotEmpty) buffer.write('\n');
          buffer.write(el.text);
        }
      }
      return buffer.toString();
    });

    runtime.onMessage('elements_find', (dynamic args) {
      final keys = (args[0] as List).cast<int>();
      final selector = args[1] as String;
      final List<int> resultKeys = [];
      for (final key in keys) {
        final el = _elements[key];
        if (el != null) {
          final matches = el.select(selector);
          if (matches != null) {
            for (final match in matches) {
              _elementKey++;
              _elements[_elementKey] = match;
              resultKeys.add(_elementKey);
            }
          }
        }
      }
      return jsonEncode(resultKeys);
    });

    runtime.onMessage('elements_children', (dynamic args) {
      final keys = (args as List).cast<int>();
      final List<int> resultKeys = [];
      for (final key in keys) {
        final el = _elements[key];
        if (el != null) {
          for (final child in el.children) {
            _elementKey++;
            _elements[_elementKey] = child;
            resultKeys.add(_elementKey);
          }
        }
      }
      return jsonEncode(resultKeys);
    });

    runtime.onMessage('element_call', (dynamic args) {
      final method = args[0] as String;
      final key = args[1] as int;
      final element = _elements[key];

      if (element == null) return null;

      final methodArgs = args.length > 2 ? args[2] : [];

      dynamic result;

      switch (method) {
        case 'text':
          result = element.text;
          break;
        case 'html':
        case 'innerHtml':
          result = element.innerHtml;
          break;
        case 'outerHtml':
          result = element.outerHtml;
          break;
        case 'addClass':
          element.classes.add(methodArgs[0]);
          break;
        case 'removeClass':
          element.classes.remove(methodArgs[0]);
          break;
        case 'hasClass':
          result = element.classes.contains(methodArgs[0]);
          break;
        case 'attr':
          result = element.attributes[methodArgs[0]] ?? '';
          break;
        case 'setAttr':
          element.attributes[methodArgs[0]] = methodArgs[1];
          break;
        case 'removeAttr':
          element.attributes.remove(methodArgs[0]);
          break;
        case 'val':
          result = element.attributes['value'] ?? '';
          break;
        case 'setVal':
          element.attributes['value'] = methodArgs[0];
          break;
        case 'children':
          final children = element.children;
          List<int> keys = [];
          for (var child in children) {
            _elementKey++;
            _elements[_elementKey] = child;
            keys.add(_elementKey);
          }
          result = jsonEncode(keys);
          break;
        case 'parent':
          final parent = element.parent;
          if (parent != null) {
            _elementKey++;
            _elements[_elementKey] = parent;
            result = _elementKey;
          }
          break;
        case 'find':
          final selector = methodArgs[0];
          final elements = element.select(selector);
          List<int> keys = [];
          for (var el in elements ?? []) {
            _elementKey++;
            _elements[_elementKey] = el;
            keys.add(_elementKey);
          }
          result = jsonEncode(keys);
          break;
        case 'next':
          final next = element.nextElementSibling;
          if (next != null) {
            _elementKey++;
            _elements[_elementKey] = next;
            result = _elementKey;
          }
          break;
        case 'prev':
          final prev = element.previousElementSibling;
          if (prev != null) {
            _elementKey++;
            _elements[_elementKey] = prev;
            result = _elementKey;
          }
          break;
        case 'append':
          final htmlToAppend = methodArgs[0];
          final newNodes = parseFragment(htmlToAppend).nodes.toList();
          for (var node in newNodes) {
            element.append(node);
          }
          break;
        case 'prepend':
          final htmlToPrepend = methodArgs[0];
          final newNodes = parseFragment(htmlToPrepend).nodes.toList();
          for (var node in newNodes.reversed) {
            element.insertBefore(node, element.firstChild);
          }
          break;
        case 'empty':
          element.children.clear();
          break;
        case 'remove':
          element.remove();
          break;
        default:
          result = 'Unsupported method: $method';
      }

      return result;
    });

    runtime.evaluate('''
class Element {
  constructor(key) {
    this._key = key;
  }

  _call(method, args = []) {
    return sendMessage("element_call", JSON.stringify([method, this._key, args]));
  }

  text() { return this._call("text"); }
  html() { return this._call("html"); }
  outerHtml() { return this._call("outerHtml"); }
  val() { return this._call("val"); }
  attr(name, value) {
    if (value === undefined) return this._call("attr", [name]);
    return this.setAttr(name, value);
  }
  hasClass(cls) { return this._call("hasClass", [cls]); }

  _related(method) {
    const key = this._call(method);
    return new ElementCollection(key == null ? [] : [new Element(key)]);
  }

  addClass(cls) { this._call("addClass", [cls]); return this; }
  removeClass(cls) { this._call("removeClass", [cls]); return this; }
  setAttr(name, value) { this._call("setAttr", [name, value]); return this; }
  removeAttr(name) { this._call("removeAttr", [name]); return this; }
  setVal(value) { this._call("setVal", [value]); return this; }

  append(html) { this._call("append", [html]); return this; }
  prepend(html) { this._call("prepend", [html]); return this; }
  empty() { this._call("empty"); return this; }
  remove() { this._call("remove"); return this; }

  children() {
    const keys = JSON.parse(this._call("children"));
    return new ElementCollection(keys.map(k => new Element(k)));
  }

  find(selector) {
    const keys = JSON.parse(this._call("find", [selector]));
    return new ElementCollection(keys.map(k => new Element(k)));
  }

  parent() { return this._related("parent"); }
  next() { return this._related("next"); }
  prev() { return this._related("prev"); }
}

class ElementCollection {
  constructor(elements) {
    this.elements = elements;
  }

  text() {
    if (this.elements.length === 0) return "";
    if (this.elements.length === 1) return this.elements[0].text();
    const keys = this.elements.map(el => el._key);
    return sendMessage("elements_text", JSON.stringify(keys)) ?? "";
  }

  html() {
    return this.elements.length ? this.elements[0].html() : "";
  }

  outerHtml() {
    return this.elements.length ? this.elements[0].outerHtml() : "";
  }

  attr(name, value) {
    if (value !== undefined) {
      this.elements.forEach(el => el.setAttr(name, value));
      return this;
    }
    return this.elements.length ? this.elements[0].attr(name) : "";
  }

  hasClass(cls) {
    return this.elements.length ? this.elements[0].hasClass(cls) : false;
  }

  each(fn) {
    for (let i = 0; i < this.elements.length; i++) {
      if (fn.call(this.elements[i], i, this.elements[i]) === false) break;
    }
    return this;
  }

  eq(index) {
    const idx = index < 0 ? this.elements.length + index : index;
    const el = this.elements[idx];
    return new ElementCollection(el ? [el] : []);
  }

  map(fn) {
    return new ElementCollection(this.elements.map((el, i) => fn.call(el, i, el)));
  }

  filter(fn) {
    return new ElementCollection(this.elements.filter(function (el, i) {
      try {
        return fn.call(el, i, el);
      } catch (_) {
        return false;
      }
    }));
  }

  addClass(cls) {
    this.elements.forEach(el => el.addClass(cls));
    return this;
  }

  removeClass(cls) {
    this.elements.forEach(el => el.removeClass(cls));
    return this;
  }

  setAttr(name, value) {
    this.elements.forEach(el => el.setAttr(name, value));
    return this;
  }

  removeAttr(name) {
    this.elements.forEach(el => el.removeAttr(name));
    return this;
  }

  setVal(value) {
    this.elements.forEach(el => el.setVal(value));
    return this;
  }

  append(html) {
    this.elements.forEach(el => el.append(html));
    return this;
  }

  prepend(html) {
    this.elements.forEach(el => el.prepend(html));
    return this;
  }

  empty() {
    this.elements.forEach(el => el.empty());
    return this;
  }

  remove() {
    this.elements.forEach(el => el.remove());
    return this;
  }

  find(selector) {
    if (this.elements.length === 0) return new ElementCollection([]);
    if (this.elements.length === 1) return this.elements[0].find(selector);
    const keys = this.elements.map(el => el._key);
    const resultKeys = JSON.parse(sendMessage("elements_find", JSON.stringify([keys, selector])));
    return new ElementCollection(resultKeys.map(k => new Element(k)));
  }

  children() {
    if (this.elements.length === 0) return new ElementCollection([]);
    if (this.elements.length === 1) return this.elements[0].children();
    const keys = this.elements.map(el => el._key);
    const resultKeys = JSON.parse(sendMessage("elements_children", JSON.stringify(keys)));
    return new ElementCollection(resultKeys.map(k => new Element(k)));
  }

  parent() {
    return new ElementCollection(this.elements.flatMap(el => el._related("parent").elements));
  }

  next() {
    return new ElementCollection(this.elements.flatMap(el => el._related("next").elements));
  }

  prev() {
    return new ElementCollection(this.elements.flatMap(el => el._related("prev").elements));
  }

  first() {
    return this.eq(0);
  }

  last() {
    return this.eq(-1);
  }

  get(index) {
    if (index === undefined) return this.elements.slice();
    const idx = index < 0 ? this.elements.length + index : index;
    return this.elements[idx] || new ElementCollection([]);
  }

  get length() {
    return this.elements.length;
  }

  toArray() {
    return this.elements;
  }

  [Symbol.iterator]() {
    return this.elements[Symbol.iterator]();
  }
}

function load(html) {
  const rootKey = sendMessage("load", JSON.stringify([html]));
  const root = new Element(rootKey);

  const \$ = function(input) {
    if (input instanceof ElementCollection) {
      return input;
    } else if (input instanceof Element) {
      return new ElementCollection([input]);
    } else if (typeof input === "string") {
      return root.find(input); // returns ElementCollection
    } else if (input && input._key) {
      return new ElementCollection([new Element(input._key)]);
    } else {
      return new ElementCollection([new Element(input)]);
    }
  };

  \$.html = function() {
    return root.outerHtml();
  };
  \$.root = root;
  \$.Element = Element;
  \$.Collection = ElementCollection;

  return \$;
}
  ''');
  }

  void dispose() {
    if (_elements.isEmpty) return;
    _elements.clear();
    _elementKey = 0;
  }
}
