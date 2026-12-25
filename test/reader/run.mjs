// Needs Node 22 for its WebSocket, and Chrome or Edge; no npm packages.
//
//   node test/reader/run.mjs [--only TEXT] [--jobs N] [--chrome PATH]
//       [--webkit DIR] [--shots DIR] [--tests FILE] [--book PATH] [--fonts DIR]
//
// --webkit DIR holds playwright-core (node_modules) and its WebKit (browsers).
// --shots saves what page.shot(name) takes; --fonts has files named song and kai.
// --tests runs another file's tests, --book serves yours at /book/own.epub.
// Outside the app the page's messages go to window.__messages and window.__answer
// replies (app.js, `post`).
import assert from 'node:assert/strict'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { createServer } from 'node:http'
import { availableParallelism } from 'node:os'
import { extname, join, resolve, sep } from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { books } from './books.mjs'
import { launchChrome, launchWebKit } from './browsers.mjs'
import { helpers } from './in-page.mjs'

const root = fileURLToPath(new URL('../..', import.meta.url))
const pageRoot = resolve(root, 'assets', 'reader')
const flag = name => {
    const i = process.argv.indexOf(name)
    return i > 0 ? process.argv[i + 1] : undefined
}
const { tests } = await import(flag('--tests') ? pathToFileURL(resolve(flag('--tests'))) : './tests.mjs')

const types = {
    '.js': 'text/javascript', '.css': 'text/css', '.html': 'text/html; charset=utf-8',
    '.woff2': 'font/woff2', '.otf': 'font/otf', '.svg': 'image/svg+xml',
    '.epub': 'application/epub+zip',
}
const server = createServer((req, res) => {
    const path = decodeURIComponent(new URL(req.url, 'http://localhost').pathname)
    let body = null
    let type = '.epub'
    if (books[path]) body = books[path]()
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

const { openTab, quit } = await (flag('--webkit') ? launchWebKit(flag('--webkit')) : launchChrome(flag('--chrome')))

const openPage = async () => {
    const tab = await openTab(`${origin}/reader/index.html?book=${encodeURIComponent('/book/test.epub')}`)
    const evaluate = (fn, ...args) => tab.run(`(${fn})(...${JSON.stringify(args)})`)
    try {
        // Wait for the book to open on its first page.
        await evaluate(async () => {
            const end = performance.now() + 20000
            while (!globalThis.__messages?.some(m => m.type === 'relocate')) {
                if (performance.now() > end) throw new Error('the book did not open')
                await new Promise(r => setTimeout(r, 25))
            }
        })
        await evaluate(helpers)
    } catch (e) {
        await tab.close()
        throw new Error([e.message, ...tab.errors].join('\n'))
    }
    return {
        evaluate,
        errors: tab.errors,
        resize: tab.resize,
        shot: async name => {
            if (shots) writeFileSync(join(shots, `${name}.png`), await tab.picture())
        },
        close: tab.close,
    }
}

const TEST_TIMEOUT_MS = 60000
const only = flag('--only')
const shots = flag('--shots')
if (shots) mkdirSync(shots, { recursive: true })
const chosen = tests.filter(x => !only || x.name.includes(only))
const jobs = Number(flag('--jobs') ?? Math.min(8, availableParallelism() >> 1)) || 1
let failed = 0
const started = performance.now()

const runTest = async ({ name, run }) => {
    const t0 = performance.now()
    let page
    let timer
    const timeout = new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error(`timed out after ${TEST_TIMEOUT_MS / 1000} s`)), TEST_TIMEOUT_MS)
    })
    try {
        await Promise.race([timeout, (async () => {
            page = await openPage()
            await run(page, assert)
        })()])
        assert.deepEqual(page.errors, [], 'errors in the page')
        console.log(`ok   ${name} (${Math.round(performance.now() - t0)} ms)`)
    } catch (e) {
        failed++
        console.log(`FAIL ${name}\n     ${String(e?.message ?? e).split('\n').join('\n     ')}`)
    } finally {
        clearTimeout(timer)
        await page?.close()
    }
}

try {
    if (!chosen.length) throw new Error(`no page test matches ${only}`)
    const waiting = chosen.values()
    await Promise.all(Array.from({ length: jobs }, async () => {
        for (const test of waiting) await runTest(test)
    }))
    console.log(`${chosen.length - failed} passed, ${failed} failed (${((performance.now() - started) / 1000).toFixed(1)} s)`)
} catch (e) {
    failed++
    console.log(String(e?.message ?? e))
} finally {
    await quit()
    server.close()
}
process.exit(failed ? 1 : 0)
