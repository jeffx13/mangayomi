/// cheerio as a plugin calls it, over the page that [JsCheerio] keeps.
const cheerioFunctions = r'''
const load = (() => {
  const ask = (...call) => JSON.parse(sendMessage("cheerio", JSON.stringify(call)));

  // The same node is always the same object.
  const known = [];
  const nodesOf = numbers =>
    numbers.map(number => known[number] || (known[number] = new PageNode(number)));
  const numbersOf = nodes =>
    nodes.filter(node => node instanceof PageNode).map(node => node._number);
  const related = (nodes, way, until = null, first = false) =>
    nodesOf(ask("related", numbersOf(nodes), way, until, first));

  // A node, several of them or a collection, as an array.
  const listOf = what => what == null ? []
    : typeof what === "object" && what[Symbol.iterator] ? [...what].flatMap(listOf)
    : [what];
  const isHtml = text => /<[a-zA-Z!][^]*>/.test(text);
  const isTag = node =>
    node instanceof PageNode && ["tag", "script", "style"].includes(node.type);
  const textOf = nodes => ask("text", numbersOf(nodes));
  const outerOf = nodes => ask("outer", numbersOf(nodes));
  const contains = (outer, inner) => {
    for (let up = inner.parentNode; up; up = up.parentNode) {
      if (up === outer) return true;
    }
    return false;
  };

  // A selector or nodes, as Dart takes them.
  const told = by => typeof by === "string" ? by : numbersOf(listOf(by));

  // Those of the list that a selector, a function or nodes mean, or the rest.
  const pick = (list, by, wanted = true) => {
    let test;
    if (typeof by === "function") {
      test = (item, i) => !!by.call(item, i, item);
    } else {
      const meant = new Set(typeof by === "string"
        ? nodesOf(ask("matching", numbersOf(list), by)) : listOf(by));
      test = item => meant.has(item);
    }
    return list.filter((item, i) => test(item, i) === wanted);
  };

  const flags = /^(?:autofocus|autoplay|async|checked|controls|defer|disabled|hidden|loop|multiple|open|readonly|required|scoped|selected)$/i;
  const attribute = (node, name) => {
    if (!isTag(node)) return undefined;
    if (name === undefined) return ask("attributes", node._number);
    const value = ask("attribute", node._number, name);
    if (value !== null) return flags.test(name) ? name : value;
    return name === "value" && node.name === "option" ? textOf([node]) : undefined;
  };
  const words = text => String(text ?? "").split(/\s+/).filter(Boolean);

  class PageNode {
    constructor(number) { this._number = number; }
    get _kind() { return this._told || (this._told = ask("kind", this._number)); }
    get type() { return this._kind[0]; }
    get name() { return this._kind[1]; }
    get tagName() { return this.name; }
    get nodeType() { return { text: 3, comment: 8, root: 9 }[this.type] || 1; }
    get data() { return ask("data", this._number) ?? undefined; }
    set data(text) { ask("setText", [this._number], String(text)); }
    get nodeValue() { return this.data; }
    set nodeValue(text) { this.data = text; }
    get attribs() {
      if (!isTag(this)) return undefined;
      const set = (name, value) => ask("setAttribute", [this._number], name, value);
      return new Proxy(attribute(this), {
        set: (all, name, value) => { set(name, all[name] = String(value)); return true; },
        deleteProperty: (all, name) => { set(name, null); return delete all[name]; },
      });
    }
    get children() {
      return this.nodeType === 3 || this.nodeType === 8
        ? undefined : related([this], "contents");
    }
    get childNodes() { return this.children; }
    get firstChild() { return this.children?.[0] ?? null; }
    get lastChild() { return this.children?.slice(-1)[0] ?? null; }
    get parentNode() { return related([this], "parentNode")[0] ?? null; }
    get parent() { return this.parentNode; }
    get nextSibling() { return related([this], "nextSibling")[0] ?? null; }
    get next() { return this.nextSibling; }
    get previousSibling() { return related([this], "previousSibling")[0] ?? null; }
    get prev() { return this.previousSibling; }
  }

  class Cheerio {
    constructor(items, before, $) {
      items.forEach((item, i) => { this[i] = item; });
      this.length = items.length;
      this.prevObject = before;
      this._$ = $;
    }
    [Symbol.iterator]() { return this.toArray()[Symbol.iterator](); }
    _make(items) { return new Cheerio(items, this, this._$); }

    get(i) { return i === undefined ? this.toArray() : this[i < 0 ? this.length + i : i]; }
    toArray() { return Array.prototype.slice.call(this); }
    eq(i) { return this._make(this.toArray().slice(i, +i === -1 ? undefined : +i + 1)); }
    first() { return this.eq(0); }
    last() { return this.eq(-1); }
    slice(from, to) { return this._make(this.toArray().slice(from, to)); }
    end() { return this.prevObject || this._make([]); }
    each(fn) {
      for (let i = 0; i < this.length; i++) {
        if (fn.call(this[i], i, this[i]) === false) break;
      }
      return this;
    }
    map(fn) {
      return this._make(this.toArray().flatMap((item, i) => fn.call(item, i, item) ?? []));
    }
    filter(by) { return this._make(pick(this.toArray(), by)); }
    not(by) { return this._make(pick(this.toArray(), by, false)); }
    is(by) { return pick(this.toArray(), by).length > 0; }
    has(by) { return this.filter((i, node) => this._make([node]).find(by).length > 0); }
    index(what) {
      if (what === undefined) return this.parent().children().toArray().indexOf(this[0]);
      return typeof what === "string"
        ? this._$(what).toArray().indexOf(this[0])
        : this.toArray().indexOf(listOf(what)[0]);
    }
    add(what, context) {
      const all = [...this, ...this._$(what, context)];
      return this._make(nodesOf(ask("ordered", numbersOf(all))));
    }
    addBack(by) {
      const before = this.prevObject;
      return before ? this.add(by === undefined ? before : before.filter(by)) : this;
    }

    find(by) {
      return this._make(typeof by === "string"
        ? nodesOf(ask("find", numbersOf(this.toArray()), by))
        : listOf(by).filter(node => this.toArray().some(outer => contains(outer, node))));
    }
    closest(by) {
      return this._make(by == null ? []
        : nodesOf(ask("closest", numbersOf(this.toArray()), told(by))));
    }
    _go(way, by, until, first) {
      const found = related(
        this.toArray(), way, until == null ? null : told(until), first);
      return this._make(by == null ? found : pick(found, by));
    }
    contents() { return this._go("contents"); }
    children(by) { return this._go("children", by); }
    siblings(by) { return this._go("siblings", by); }
    parent(by) { return this._go("parents", by, null, true); }
    parents(by) { return this._go("parents", by); }
    parentsUntil(until, by) { return this._go("parents", by, until); }
    next(by) { return this._go("nextAll", by, null, true); }
    nextAll(by) { return this._go("nextAll", by); }
    nextUntil(until, by) { return this._go("nextAll", by, until); }
    prev(by) { return this._go("prevAll", by, null, true); }
    prevAll(by) { return this._go("prevAll", by); }
    prevUntil(until, by) { return this._go("prevAll", by, until); }

    text(value) {
      if (value === undefined) return textOf(this.toArray());
      return this.each((i, node) => ask("setText", numbersOf([node]), String(
        typeof value === "function" ? value.call(node, i, textOf([node])) : value)));
    }
    html(value) {
      if (value !== undefined) return this.empty().append(value);
      return this[0] instanceof PageNode ? ask("inner", this[0]._number) : null;
    }
    toString() { return outerOf(this.toArray()); }

    attr(name, value) {
      if (name && typeof name === "object") {
        for (const key of Object.keys(name)) this.attr(key, name[key]);
        return this;
      }
      if (value === undefined) return attribute(this[0], name);
      return this.each((i, node) => {
        const set = typeof value === "function"
          ? value.call(node, i, attribute(node, name)) : value;
        if (isTag(node)) {
          ask("setAttribute", [node._number], name, set === null ? null : String(set));
        }
      });
    }
    removeAttr(names) {
      for (const name of words(names)) this.attr(name, null);
      return this;
    }
    prop(name, value) {
      if (value !== undefined) {
        return this.attr(name, value === true ? "" : value === false ? null : value);
      }
      const node = this[0];
      if (!isTag(node)) return undefined;
      switch (name) {
        case "tagName": case "nodeName": return node.name.toUpperCase();
        case "outerHTML": return outerOf([node]);
        case "innerHTML": return this.html();
        case "textContent": case "innerText": return textOf([node]);
      }
      return flags.test(name) ? attribute(node, name) !== undefined : attribute(node, name);
    }
    data(name) {
      const text = this.attr("data-" + name.replace(/[A-Z]/g, c => "-" + c.toLowerCase()));
      try {
        const value = JSON.parse(text);
        return String(value) === text || typeof value === "object" ? value : text;
      } catch (_) {
        return text;
      }
    }
    val(value) {
      const area = this[0]?.name === "textarea";
      if (value !== undefined) return area ? this.text(value) : this.attr("value", value);
      if (this[0]?.name !== "select") return area ? this.text() : this.attr("value");
      const chosen = this.find("option[selected]");
      return (chosen.length ? chosen : this.find("option")).first().attr("value");
    }
    css(name) {
      const rules = (this.attr("style") ?? "").split(";").map(rule => rule.split(/:([^]*)/));
      return rules.find(rule => rule[0].trim() === name)?.[1]?.trim();
    }
    hasClass(name) {
      return this.toArray().some(node => words(attribute(node, "class")).includes(name));
    }
    addClass(names) {
      return this.attr("class", (i, now) => [...new Set(words(now).concat(words(names)))].join(" "));
    }
    removeClass(names) {
      if (names === undefined) return this.attr("class", null);
      const gone = words(names);
      return this.each((i, node) => {
        const now = attribute(node, "class");
        if (now === undefined) return;
        this._$(node).attr("class", words(now).filter(name => !gone.includes(name)).join(" "));
      });
    }
    toggleClass(name, on) {
      return this.each((i, node) => {
        const one = this._$(node);
        (on ?? !one.hasClass(name)) ? one.addClass(name) : one.removeClass(name);
      });
    }

    _insert(place, content) {
      const last = this.length - 1;
      return this.each((i, node) => {
        const replace = place === "replaceWith";
        const items = content.map(item => typeof item !== "function" ? item
          : item.call(node, i, replace ? node : ask("inner", node._number)));
        ask("insert", node._number, place, listOf(items).map(
          item => item instanceof PageNode ? item._number : String(item)), !replace && i < last);
      });
    }
    append(...content) { return this._insert("append", content); }
    prepend(...content) { return this._insert("prepend", content); }
    before(...content) { return this._insert("before", content); }
    after(...content) { return this._insert("after", content); }
    replaceWith(content) { return this._insert("replaceWith", [content]); }
    appendTo(target) { this._$(target).append(this); return this; }
    prependTo(target) { this._$(target).prepend(this); return this; }
    insertBefore(target) { this._$(target).before(this); return this; }
    insertAfter(target) { this._$(target).after(this); return this; }
    wrap(wrapper) {
      return this.each((i, node) => {
        const around = this._$(typeof wrapper === "function"
          ? wrapper.call(node, i, node) : wrapper).first().clone();
        this._$(node).before(around);
        let inner = around;
        while (inner.children().length) inner = inner.children().first();
        inner.append(node);
      });
    }
    unwrap() {
      this.parent().not("body").each((i, node) => this._$(node).replaceWith(node.children));
      return this;
    }
    remove(by) {
      const gone = by === undefined ? this.toArray() : pick(this.toArray(), by);
      ask("remove", numbersOf(gone));
      return this;
    }
    empty() { ask("empty", numbersOf(this.toArray())); return this; }
    clone() { return this._make(nodesOf(ask("copy", numbersOf(this.toArray())))); }
  }

  return function load(content, options, isDocument) {
    if (content == null) throw new Error("cheerio.load() expects a string");
    const html = typeof content === "object" ? outerOf(listOf(content)) : String(content);
    const [root] = nodesOf([ask("load", html, isDocument !== false)]);
    const $ = (what, context) => {
      if (what instanceof Cheerio) return what;
      if (typeof what !== "string") return new Cheerio(listOf(what), undefined, $);
      if (isHtml(what)) return new Cheerio($.parseHTML(what), undefined, $);
      return (context == null ? $.root() : $(context)).find(what);
    };
    $.root = () => new Cheerio([root], undefined, $);
    $.html = $.xml = what => outerOf(
      typeof what === "string" || what instanceof PageNode || what?.[Symbol.iterator]
        ? $(what).toArray() : [root]);
    $.text = what => textOf(what == null ? [root] : listOf(what));
    $.parseHTML = html => nodesOf(ask("parse", String(html)));
    $.contains = contains;
    $.load = load;
    return $;
  };
})();
''';
