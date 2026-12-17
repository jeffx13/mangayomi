// Page tests for the book reader (assets/reader): a generated EPUB opened in
// headless Chrome, driven over the DevTools protocol. No npm packages: Node
// 22 or later (for its WebSocket) and Chrome, Chromium or Edge.
//
//   node test/reader/run.mjs [--only TEXT] [--chrome PATH] [--shots DIR]
//       [--tests FILE] [--book PATH] [--fonts DIR]
//
// --shots saves a PNG wherever a test calls page.shot(name), to look at.
// --tests runs another file's tests, and --book serves a book of yours to
// them at /book/own.epub: to see what the page does with it. --fonts has the
// files the app downloads for Chinese books, named song and kai.
// Each test opens the page afresh on a phone-sized screen. Outside the app
// the page puts what it would send the app in window.__messages, and asks
// window.__answer for replies (reader.js, `post`).
import assert from 'node:assert/strict'
import { spawn } from 'node:child_process'
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { tmpdir } from 'node:os'
import { extname, join, resolve, sep } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const root = fileURLToPath(new URL('../..', import.meta.url))
const pageRoot = resolve(root, 'assets', 'reader')
const flag = name => {
    const i = process.argv.indexOf(name)
    return i > 0 ? process.argv[i + 1] : undefined
}
const { tests } = await import(flag('--tests') ? pathToFileURL(resolve(flag('--tests'))) : './tests.mjs')

// ---------------------------------------------------------------------------
// The book: three chapters, a footnote, a link across chapters
// ---------------------------------------------------------------------------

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

// A sentence of over 200 characters, and a paragraph with no full stop at
// all, with "zephyr" deep inside.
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

// One chapter of some 700 KB, which the page lays out in parts, with a short
// line repeated all through it.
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

// One file whose contents items are anchors in it, the last under the one
// before: One at its top, Two a quarter of the way in, Three further on.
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

const epub = makeEpub(false)
const fixedEpub = makeEpub(true)
// Chapter one runs over two files.
const mergedEpub = makeEpub(false, true)

// ---------------------------------------------------------------------------
// The page's server, and Chrome
// ---------------------------------------------------------------------------

const types = {
    '.js': 'text/javascript', '.css': 'text/css', '.html': 'text/html; charset=utf-8',
    '.woff2': 'font/woff2', '.otf': 'font/otf', '.svg': 'image/svg+xml',
    '.epub': 'application/epub+zip',
}
const server = createServer((req, res) => {
    const path = decodeURIComponent(new URL(req.url, 'http://localhost').pathname)
    let body = null
    let type = '.epub'
    if (path === '/book/test.epub') body = epub
    else if (path === '/book/fixed.epub') body = fixedEpub
    else if (path === '/book/merged.epub') body = mergedEpub
    else if (path === '/book/long.epub') body = makeLongEpub()
    else if (path === '/book/anchors.epub') body = makeAnchorsEpub()
    else if (path === '/book/own.epub') body = readFileSync(flag('--book'))
    else if (path.startsWith('/reader/')) {
        const file = resolve(pageRoot, path.slice('/reader/'.length))
        const font = flag('--fonts') && join(flag('--fonts'), path.slice('/reader/fonts/'.length))
        if (file.startsWith(pageRoot + sep) && existsSync(file)) {
            body = readFileSync(file)
            type = extname(file)
        } else if (font && /\/fonts\/(song|kai)$/.test(path)) {
            body = readFileSync(font)
            type = ''
        }
    }
    if (!body) {
        res.writeHead(404)
        res.end()
        return
    }
    res.writeHead(200, { 'Content-Type': types[type] ?? 'application/octet-stream', 'Cache-Control': 'no-store' })
    res.end(body)
})
await new Promise(ok => server.listen(0, '127.0.0.1', ok))
const origin = `http://127.0.0.1:${server.address().port}`

const chromePath = flag('--chrome') ?? process.env.CHROME ?? [
    'C:/Program Files/Google/Chrome/Application/chrome.exe',
    'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
    '/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
].find(p => existsSync(p))
if (!chromePath) throw new Error('No Chrome found: pass --chrome PATH or set CHROME')
const profile = mkdtempSync(join(tmpdir(), 'reader-test-'))
const chrome = spawn(chromePath, [
    '--headless=new', '--no-first-run', '--no-default-browser-check', '--disable-gpu',
    '--disable-extensions', '--remote-debugging-port=0', `--user-data-dir=${profile}`,
    // CI's Ubuntu doesn't let Chrome create its sandbox.
    ...(process.env.CI ? ['--no-sandbox'] : []),
    'about:blank',
], { stdio: ['ignore', 'ignore', 'pipe'] })
const browserUrl = await new Promise((ok, fail) => {
    let err = ''
    chrome.stderr.on('data', d => {
        err += d
        const m = /DevTools listening on (ws:\/\/\S+)/.exec(err)
        if (m) ok(m[1])
    })
    chrome.on('exit', code => fail(new Error(`Chrome quit (${code}): ${err}`)))
    setTimeout(() => fail(new Error(`Chrome did not start: ${err}`)), 30000)
})

const socket = new WebSocket(browserUrl)
await new Promise((ok, fail) => {
    socket.onopen = ok
    socket.onerror = () => fail(new Error('no DevTools connection'))
})
let lastId = 0
const pending = new Map()
const listeners = new Set()
socket.onmessage = ({ data }) => {
    const m = JSON.parse(data)
    const call = pending.get(m.id)
    if (call) {
        pending.delete(m.id)
        if (m.error) call.fail(new Error(`${call.method}: ${m.error.message}`))
        else call.ok(m.result)
    } else for (const listen of listeners) listen(m)
}
const send = (method, params = {}, sessionId) => new Promise((ok, fail) => {
    const id = ++lastId
    pending.set(id, { ok, fail, method })
    socket.send(JSON.stringify({ id, method, params, sessionId }))
})

/** The reader on the test book, in a new tab of 390×844, ready to drive. */
const openPage = async () => {
    const { targetId } = await send('Target.createTarget', { url: 'about:blank' })
    const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true })
    const call = (method, params) => send(method, params, sessionId)
    const errors = []
    const onEvent = m => {
        if (m.sessionId !== sessionId) return
        if (m.method === 'Runtime.exceptionThrown') {
            errors.push(m.params.exceptionDetails.exception?.description
                ?? m.params.exceptionDetails.text)
        }
    }
    listeners.add(onEvent)
    await call('Emulation.setDeviceMetricsOverride', {
        width: 390, height: 844, deviceScaleFactor: 2, mobile: true,
    })
    await call('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 })
    await call('Runtime.enable')
    await call('Page.navigate', {
        url: `${origin}/reader/index.html?book=${encodeURIComponent('/book/test.epub')}`,
    })
    const evaluate = async (fn, ...args) => {
        const r = await call('Runtime.evaluate', {
            expression: `(${fn})(...${JSON.stringify(args)})`,
            awaitPromise: true,
            returnByValue: true,
            userGesture: true,
        })
        if (r.exceptionDetails) {
            throw new Error(r.exceptionDetails.exception?.description ?? r.exceptionDetails.text)
        }
        return r.result.value
    }
    // Wait for the book to open on its first page.
    await evaluate(async () => {
        const end = performance.now() + 20000
        while (!globalThis.__messages?.some(m => m.type === 'relocate')) {
            if (performance.now() > end) throw new Error('the book did not open')
            await new Promise(r => setTimeout(r, 25))
        }
    })
    await evaluate(helpers)
    return {
        evaluate,
        errors,
        shot: async name => {
            if (!shots) return
            const { data } = await call('Page.captureScreenshot', { format: 'png' })
            writeFileSync(join(shots, `${name}.png`), Buffer.from(data, 'base64'))
        },
        close: async () => {
            listeners.delete(onEvent)
            await send('Target.closeTarget', { targetId })
        },
    }
}

/** What every test may use in the page, as `t`. */
const helpers = () => {
    const t = (globalThis.t = {})
    t.sleep = ms => new Promise(r => setTimeout(r, ms))
    /** Polls [condition] for its first truthy value; else fails with [what] timed out. */
    t.until = async (condition, what, ms = 5000) => {
        const end = performance.now() + ms
        for (;;) {
            const value = await condition()
            if (value) return value
            if (performance.now() > end) throw new Error(`timed out waiting for ${what}`)
            await t.sleep(15)
        }
    }
    t.view = () => document.querySelector('foliate-view')
    t.contents = () => t.view().renderer.getContents()
    t.doc = (index = 0) => t.contents().find(c => c.index === index)?.doc
    t.at = () => __messages.length
    t.goToSection = (id, fraction = 0) => {
        const sections = t.view().book.sections
        const href = t.view().book.resources?.getItemByID?.(id)?.href ?? id
        const found = sections.findIndex(s => s.id === href)
        const index = found >= 0 ? found : Number(id)
        return t.view().renderer.goTo({ index, anchor: () => fraction })
    }
    t.since = (at, type) => __messages.slice(at).filter(m => !type || m.type === type)
    /** Selects [text] in [doc] (its [nth] occurrence), as a long press would. */
    t.select = (doc, text, nth = 0) => {
        const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT)
        let seen = 0
        for (let node; (node = walker.nextNode());) {
            for (let i = node.data.indexOf(text); i >= 0; i = node.data.indexOf(text, i + 1)) {
                if (seen++ < nth) continue
                const range = doc.createRange()
                range.setStart(node, i)
                range.setEnd(node, i + text.length)
                const sel = doc.getSelection()
                sel.removeAllRanges()
                sel.addRange(range)
                return range
            }
        }
        throw new Error(`no "${text}" in the page`)
    }
    t.menu = () => document.getElementById('menu')
    t.buttons = () => [...t.menu().querySelectorAll('button')].map(b => b.textContent || b.getAttribute('aria-label'))
    /** Presses the menu button [label] as a finger would. */
    t.press = label => {
        const b = [...t.menu().querySelectorAll('button')]
            .find(x => (x.textContent || x.getAttribute('aria-label')) === label)
        if (!b) throw new Error(`no ${label} in the menu: ${t.buttons()}`)
        b.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, cancelable: true }))
        b.click()
    }
    /** A tap on the page: the touch, then the click it sends. */
    t.tap = async (doc, x, y, { click = true } = {}) => {
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true }))
        await t.sleep(60)
        doc.dispatchEvent(new TouchEvent('touchend', { bubbles: true }))
        if (click) {
            const target = doc.elementFromPoint(x, y) ?? doc.body
            target.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true, clientX: x, clientY: y }))
        }
    }
}

// ---------------------------------------------------------------------------
// Running
// ---------------------------------------------------------------------------

const TEST_TIMEOUT_MS = 60000
const only = flag('--only')
const shots = flag('--shots')
if (shots) mkdirSync(shots, { recursive: true })
const chosen = tests.filter(x => !only || x.name.includes(only))
let failed = 0
const started = performance.now()
try {
    if (!chosen.length) throw new Error(`no page test matches ${only}`)
    for (const { name, run } of chosen) {
        const t0 = performance.now()
        let page
        try {
            let timer
            const timeout = new Promise((_, reject) => {
                timer = setTimeout(() => reject(new Error(`timed out after ${TEST_TIMEOUT_MS / 1000} s`)), TEST_TIMEOUT_MS)
            })
            try {
                await Promise.race([timeout, (async () => {
                    page = await openPage()
                    await run(page, assert)
                })()])
            } finally {
                clearTimeout(timer)
            }
            assert.deepEqual(page.errors, [], 'errors in the page')
            console.log(`ok   ${name} (${Math.round(performance.now() - t0)} ms)`)
        } catch (e) {
            failed++
            console.log(`FAIL ${name}\n     ${String(e?.message ?? e).split('\n').join('\n     ')}`)
        } finally {
            await page?.close()
        }
    }
    console.log(`${chosen.length - failed} passed, ${failed} failed (${((performance.now() - started) / 1000).toFixed(1)} s)`)
} catch (e) {
    failed++
    console.log(String(e?.message ?? e))
} finally {
    socket.close()
    chrome.kill()
    server.close()
    // Chrome may hold the profile for a moment after being told to quit.
    await new Promise(r => setTimeout(r, 300))
    try { rmSync(profile, { recursive: true, force: true }) } catch {}
}
process.exit(failed ? 1 : 0)
