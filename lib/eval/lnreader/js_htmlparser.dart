import 'package:flutter_qjs/flutter_qjs.dart';

class JsHtmlParser {
  late JavascriptRuntime runtime;
  JsHtmlParser(this.runtime);

  void init() {
    runtime.evaluate('''
const _htmlEntities = {
  amp: "&", lt: "<", gt: ">", quot: '"', apos: "'", nbsp: "\u00a0",
  ndash: "\u2013", mdash: "\u2014", lsquo: "\u2018", rsquo: "\u2019",
  ldquo: "\u201c", rdquo: "\u201d", hellip: "\u2026", copy: "\u00a9",
  reg: "\u00ae", trade: "\u2122", bull: "\u2022", middot: "\u00b7",
  laquo: "\u00ab", raquo: "\u00bb", times: "\u00d7", deg: "\u00b0",
};
function decodeHtmlEntities(text) {
  return text.replace(/&(#x[0-9a-f]+|#[0-9]+|[a-z][a-z0-9]*);/gi, (m, e) => {
    if (e[0] === "#") {
      const code = e[1] === "x" || e[1] === "X"
        ? parseInt(e.slice(2), 16) : parseInt(e.slice(1), 10);
      return code > 0 && code <= 0x10ffff ? String.fromCodePoint(code) : m;
    }
    return _htmlEntities[e] ?? m;
  });
}

class Parser {
    constructor(options = {}) {
        this.options = options;
        this.buffer = '';
    }

    isVoidElement(name) {
      return [
        "area",
        "base",
        "basefont",
        "br",
        "col",
        "command",
        "embed",
        "frame",
        "hr",
        "img",
        "input",
        "isindex",
        "keygen",
        "link",
        "meta",
        "param",
        "source",
        "track",
        "wbr",
      ].includes(name);
    }

    write(html) {
        this.buffer += html;
        let i = 0;
        let textStart = 0;
        const len = this.buffer.length;

        while (i < len) {
            const ch = this.buffer[i];

            if (ch === '<') {
                const next = this.buffer[i + 1];
                const startsTag = /[a-zA-Z!?]/.test(next || '') ||
                    (next === '/' && /[a-zA-Z]/.test(this.buffer[i + 2] || ''));
                if (!startsTag) {
                    i++;
                    continue;
                }

                // Emit any text before the tag
                if (i > textStart && this.options.ontext) {
                    const text = this.buffer.slice(textStart, i);
                    this.options.ontext(decodeHtmlEntities(text));
                }

                const tagStart = i;
                i++;

                if (next === '!' || next === '?') {
                    const isComment = this.buffer.startsWith('<!--', tagStart);
                    const end = this.buffer.indexOf(isComment ? '-->' : '>', tagStart + (isComment ? 4 : 2));
                    const close = end < 0 ? len : end + (isComment ? 3 : 1);
                    if (isComment) {
                        if (this.options.oncomment) {
                            this.options.oncomment(this.buffer.slice(tagStart + 4, end < 0 ? len : end));
                        }
                    } else if (this.options.onprocessinginstruction) {
                        const data = this.buffer.slice(tagStart + 1, end < 0 ? len : end);
                        this.options.onprocessinginstruction(data.split(/\\s/)[0], data);
                    }
                    i = close;
                    textStart = i;
                    continue;
                }

                const isClosing = this.buffer[i] === '/';
                if (isClosing) i++;

                // Parse tag name
                const nameStart = i;
                while (i < len && /[a-zA-Z0-9:-]/.test(this.buffer[i])) i++;
                const nameEnd = i;
                const tagName = this.buffer.slice(nameStart, nameEnd);

                if (isClosing) {
                    if (this.options.onclosetag) {
                        this.options.onclosetag(tagName);
                    }
                } else {
                    if (this.options.onopentagname) {
                        this.options.onopentagname(tagName);
                    }
                }

                // Parse attributes
                let attrs = {};
                let attrName = '';
                let attrValue = '';
                let readingAttrName = true;
                let inAttrQuote = null;
                let selfClosing = false;

                while (i < len && this.buffer[i] !== '>') {
                    const c = this.buffer[i];

                    // Skip over whitespace
                    if (/\\s/.test(c)) {
                        i++;
                        continue;
                    }

                    // Handle self-closing tag
                    if (c === '/' && this.buffer[i + 1] === '>') {
                        selfClosing = true;
                        i++;
                        break;
                    }

                    // Parse attribute name
                    let attrStart = i;
                    while (i < len && /[^\\s=>]/.test(this.buffer[i])) i++;
                    attrName = this.buffer.slice(attrStart, i);

                    // Skip whitespace after name
                    while (i < len && /\\s/.test(this.buffer[i])) i++;

                    // Expect '='
                    if (this.buffer[i] === '=') {
                        i++; // skip '='

                        // Skip whitespace after '='
                        while (i < len && /\\s/.test(this.buffer[i])) i++;

                        const quote = this.buffer[i];
                        if (quote === '"' || quote === "'") {
                            inAttrQuote = quote;
                            i++; // skip quote

                            const valStart = i;
                            while (i < len && this.buffer[i] !== inAttrQuote) i++;
                            attrValue = decodeHtmlEntities(this.buffer.slice(valStart, i));
                            i++; // skip closing quote
                        } else {
                            // Unquoted value
                            const valStart = i;
                            while (i < len && /[^\\s>]/.test(this.buffer[i])) i++;
                            attrValue = decodeHtmlEntities(this.buffer.slice(valStart, i));
                        }

                        // Emit merged attribute callback
                        if (this.options.onattribute) {
                            this.options.onattribute(attrName, attrValue);
                        }

                        attrs[attrName] = attrValue;
                        attrName = '';
                        attrValue = '';
                    } else {
                        // attribute without value (e.g. `disabled`)
                        if (this.options.onattribute) {
                            this.options.onattribute(attrName, "");
                        }
                        attrs[attrName] = "";
                        attrName = '';
                    }
                }

                // Skip the '>'
                i++;

                if (!isClosing) {
                    if (selfClosing && this.options.onselfclosingtag) {
                        this.options.onselfclosingtag();
                    }
                    if (this.options.onopentag) {
                        this.options.onopentag(tagName, attrs);
                    }
                    if (this.options.onopentagend) {
                        this.options.onopentagend();
                    }
                    if (this.isVoidElement(tagName.toLowerCase()) || selfClosing) {
                        if (this.options.onclosetag) {
                            this.options.onclosetag(tagName, true);
                        }
                    } else if (/^(script|style)\$/i.test(tagName)) {
                        // Raw text: no tags inside
                        const lower = this.buffer.toLowerCase();
                        const rawEnd = lower.indexOf('</' + tagName.toLowerCase(), i);
                        const stop = rawEnd < 0 ? len : rawEnd;
                        if (stop > i && this.options.ontext) {
                            this.options.ontext(this.buffer.slice(i, stop));
                        }
                        i = stop;
                    }
                }

                textStart = i;
            } else {
                i++;
            }
        }

        // Emit any remaining text
        if (textStart < len && this.options.ontext) {
            const text = this.buffer.slice(textStart, len);
            this.options.ontext(decodeHtmlEntities(text));
        }
        this.buffer = '';
    }

    end() {
        if (this.options.onend) {
            this.options.onend();
        }
    }
}
''');
  }
}
