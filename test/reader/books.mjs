const crcTable = Array.from({ length: 256 }, (_, n) => {
    let c = n
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1
    return c >>> 0
})
const crc32 = bytes => {
    let c = 0xffffffff
    for (const b of bytes) c = crcTable[(c ^ b) & 0xff] ^ (c >>> 8)
    return (c ^ 0xffffffff) >>> 0
}

/** [files] ({ name, text }) in a zip, stored uncompressed, as EPUB allows. */
const zip = files => {
    const parts = []
    const central = []
    let offset = 0
    for (const { name, text } of files) {
        const n = Buffer.from(name)
        const data = Buffer.from(text)
        const crc = crc32(data)
        const local = Buffer.alloc(30)
        local.writeUInt32LE(0x04034b50, 0)
        local.writeUInt16LE(20, 4)
        local.writeUInt32LE(crc, 14)
        local.writeUInt32LE(data.length, 18)
        local.writeUInt32LE(data.length, 22)
        local.writeUInt16LE(n.length, 26)
        const entry = Buffer.alloc(46)
        entry.writeUInt32LE(0x02014b50, 0)
        entry.writeUInt16LE(20, 4)
        entry.writeUInt16LE(20, 6)
        entry.writeUInt32LE(crc, 16)
        entry.writeUInt32LE(data.length, 20)
        entry.writeUInt32LE(data.length, 24)
        entry.writeUInt16LE(n.length, 28)
        entry.writeUInt32LE(offset, 42)
        parts.push(local, n, data)
        central.push(entry, n)
        offset += 30 + n.length + data.length
    }
    const directory = Buffer.concat(central)
    const end = Buffer.alloc(22)
    end.writeUInt32LE(0x06054b50, 0)
    end.writeUInt16LE(files.length, 8)
    end.writeUInt16LE(files.length, 10)
    end.writeUInt32LE(directory.length, 12)
    end.writeUInt32LE(offset, 16)
    return Buffer.concat([...parts, directory, end])
}

const words = ('the of and a to in was he it that his with as for had on at by '
    + 'not but from they she which or this have one were all her when there an '
    + 'river road morning letter window garden quiet evening winter carriage '
    + 'station harbour lantern promise silence orchard village journey').split(' ')
let seed = 7
const word = () => words[(seed = (seed * 1103515245 + 12345) % 2147483648) % words.length]
const filler = count => Array.from({ length: count }, (_, i) => {
    const sentence = Array.from({ length: 14 + (i % 9) }, word).join(' ')
    return `<p>${sentence[0].toUpperCase()}${sentence.slice(1)}.</p>`
}).join('\n')

const longSentence = `The ${Array.from({ length: 45 }, (_, i) => words[i % words.length]).join(' ')}.`
const runOn = Array.from({ length: 140 }, (_, i) => i === 80 ? 'zephyr' : words[(i * 7) % words.length]).join(' ')

const xhtml = (title, body) => `<?xml version="1.0" encoding="utf-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops" lang="en" xml:lang="en">
<head><title>${title}</title></head>
<body>${body}</body></html>`

const makeEpub = (fixed, mergedContents) => zip([
    { name: 'mimetype', text: 'application/epub+zip' },
    {
        name: 'META-INF/container.xml',
        text: `<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`,
    },
    {
        name: 'OEBPS/content.opf',
        text: `<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="en">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
<dc:identifier id="id">urn:uuid:5f0c7c1e-0000-4000-8000-000000000001</dc:identifier>
<dc:title>Reader Test</dc:title><dc:language>en</dc:language><dc:creator>Test</dc:creator>
<meta property="dcterms:modified">2026-01-01T00:00:00Z</meta>${fixed ? '\n<meta property="rendition:layout">pre-paginated</meta>' : ''}
</metadata>
<manifest>
<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
<item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/>
<item id="c2" href="c2.xhtml" media-type="application/xhtml+xml"/>
<item id="c3" href="c3.xhtml" media-type="application/xhtml+xml"/>
</manifest>
<spine><itemref idref="c1"/><itemref idref="c2"/><itemref idref="c3"/></spine>
</package>`,
    },
    {
        name: 'OEBPS/nav.xhtml',
        text: xhtml('Contents', `<nav epub:type="toc"><ol>
<li><a href="c1.xhtml">One</a></li>${mergedContents ? '' : '<li><a href="c2.xhtml">Two</a></li>'}<li><a href="c3.xhtml">Three</a></li>
</ol></nav>`),
    },
    {
        name: 'OEBPS/c1.xhtml',
        text: xhtml('One', `<h1>Chapter One</h1>
<p id="dawn">The coaches left London at dawn, and by noon the travellers had reached Bath.</p>
<p id="war">Nobody on the road spoke of the war<a epub:type="noteref" href="#fn1" id="r1">1</a>, though everyone thought of it.</p>
<p id="again">The coaches came back at dusk. The coaches were empty.</p>
${filler(30)}
<p id="long">${longSentence} Then Mr. Pickwick saw the lanterns by the quay, e.g. three of them, glowing 3.5 miles off. ${longSentence}</p>
<p id="runon">${runOn}</p>
<aside epub:type="footnote" id="fn1"><p>The war had ended a year before.</p></aside>`),
    },
    { name: 'OEBPS/c2.xhtml', text: xhtml('Two', `<h1>Chapter Two</h1>\n${filler(60)}`) },
    {
        name: 'OEBPS/c3.xhtml',
        text: xhtml('Three', `<h1>Chapter Three</h1>
<p>Back to <a href="c1.xhtml#war">the road</a>.</p>\n${filler(4)}`),
    },
])

// Big enough that the page lays it out in parts.
const longChapter = xhtml('Long', `<h1>Long</h1>\n${filler(2000).split('\n')
    .map((p, i) => i % 5 === 4 ? '<p>Yes.</p>' : `<p class="line-${'x'.repeat(250)}">${p.slice(3)}`).join('\n')}`)
const makeLongEpub = () => zip([
    { name: 'mimetype', text: 'application/epub+zip' },
    {
        name: 'META-INF/container.xml',
        text: `<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`,
    },
    {
        name: 'content.opf',
        text: `<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="en">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">long</dc:identifier>
<dc:title>Long</dc:title><dc:language>en</dc:language></metadata>
<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/></manifest>
<spine><itemref idref="c1"/></spine></package>`,
    },
    { name: 'c1.xhtml', text: longChapter },
])

const makeAnchorsEpub = () => zip([
    { name: 'mimetype', text: 'application/epub+zip' },
    {
        name: 'META-INF/container.xml',
        text: `<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`,
    },
    {
        name: 'content.opf',
        text: `<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="en">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">anchors</dc:identifier>
<dc:title>Anchors</dc:title><dc:language>en</dc:language>
<meta property="dcterms:modified">2026-01-01T00:00:00Z</meta></metadata>
<manifest><item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
<item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/></manifest>
<spine><itemref idref="c1"/></spine></package>`,
    },
    {
        name: 'nav.xhtml',
        text: xhtml('Contents', `<nav epub:type="toc"><ol>
<li><a href="c1.xhtml#a">One</a></li>
<li><a href="c1.xhtml#b">Two</a><ol><li><a href="c1.xhtml#c">Three</a></li></ol></li>
</ol></nav>`),
    },
    {
        name: 'c1.xhtml',
        text: xhtml('Anchors', `<h1 id="a">One</h1>\n${filler(10)}\n<h1 id="b">Two</h1>\n${filler(30)}\n<h1 id="c">Three</h1>\n${filler(10)}`),
    },
])

const svg = (width, height) => `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}">`
    + `<rect width="${width / 2}" height="${height / 2}"/></svg>`
const img = name => `<p><img src="images/${name}.svg" alt=""/></p>`
const makePicturesEpub = () => zip([
    { name: 'mimetype', text: 'application/epub+zip' },
    {
        name: 'META-INF/container.xml',
        text: `<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`,
    },
    {
        name: 'content.opf',
        text: `<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="en">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">pictures</dc:identifier>
<dc:title>Pictures</dc:title><dc:language>en</dc:language></metadata>
<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/>
<item id="c2" href="c2.xhtml" media-type="application/xhtml+xml"/>
${['map', 'ship', 'star', 'rule', 'mark'].map(n =>
        `<item id="${n}" href="images/${n}.svg" media-type="image/svg+xml"/>`).join('\n')}</manifest>
<spine><itemref idref="c1"/><itemref idref="c2"/></spine></package>`,
    },
    { name: 'images/map.svg', text: svg(600, 400) },
    { name: 'images/ship.svg', text: svg(300, 500) },
    { name: 'images/star.svg', text: svg(40, 40) },
    { name: 'images/rule.svg', text: svg(600, 20) },
    { name: 'images/mark.svg', text: svg(200, 200) },
    {
        name: 'c1.xhtml',
        text: xhtml('One', `<h1>One</h1>\n${img('star')}${img('mark')}${img('map')}${img('rule')}${img('mark')}\n${filler(4)}`),
    },
    {
        name: 'c2.xhtml',
        text: xhtml('Two', `<h1>Two</h1>\n${img('mark')}${img('mark')}\n${filler(30)}
<div><svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 300 500" width="60%"><image width="300" height="500" xlink:href="images/ship.svg"/></svg></div>
${img('map')}${filler(4)}`),
    },
])

/** A Chinese book, or one written down the page by its own style. */
const makeCjkEpub = down => {
    const line = '那天早上，港口还很暗，第一条船解开了缆绳。她沿着墙数灯，一共19盏，2024年以前从来没有少过。'
    const page = body => xhtml('一', body).replaceAll('lang="en"', 'lang="zh"')
        .replace('</head>', down ? '<style>body { writing-mode: vertical-rl; }</style></head>' : '</head>')
    return zip([
        { name: 'mimetype', text: 'application/epub+zip' },
        {
            name: 'META-INF/container.xml',
            text: `<?xml version="1.0"?><container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container"><rootfiles><rootfile full-path="content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>`,
        },
        {
            name: 'content.opf',
            text: `<?xml version="1.0" encoding="utf-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="zh">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">cjk</dc:identifier>
<dc:title>潮水的来信</dc:title><dc:language>zh</dc:language></metadata>
<manifest><item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/>
<item id="c2" href="c2.xhtml" media-type="application/xhtml+xml"/></manifest>
<spine><itemref idref="c1"/><itemref idref="c2"/></spine></package>`,
        },
        ...['c1', 'c2'].map(n => ({
            name: `${n}.xhtml`,
            text: page(`<h1>第12章</h1>\n${`<p>${line}</p>\n`.repeat(30)}`),
        })),
    ])
}

const epub = makeEpub(false)
const fixedEpub = makeEpub(true)
// Chapter one runs over two files.
const mergedEpub = makeEpub(false, true)

export const books = {
    '/book/test.epub': () => epub,
    '/book/fixed.epub': () => fixedEpub,
    '/book/merged.epub': () => mergedEpub,
    '/book/long.epub': makeLongEpub,
    '/book/anchors.epub': makeAnchorsEpub,
    '/book/pictures.epub': makePicturesEpub,
    '/book/chinese.epub': () => makeCjkEpub(false),
    '/book/down.epub': () => makeCjkEpub(true),
}
