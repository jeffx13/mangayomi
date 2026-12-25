import { spawn } from 'node:child_process'
import { existsSync, mkdtempSync, rmSync } from 'node:fs'
import { createRequire } from 'node:module'
import { tmpdir } from 'node:os'
import { join, resolve } from 'node:path'

// Takes away what WebKit learned after iOS 16.0, the oldest the app runs on, so
// that a page using it fails here as it would there.
const asOldestWebKit = `{
    const without = (owner, ...names) => { for (const name of names) delete owner?.[name] }
    without(Object, 'groupBy')
    without(Map, 'groupBy')
    without(Promise, 'withResolvers', 'try')
    without(Array, 'fromAsync')
    without(URL, 'canParse', 'parse')
    without(AbortSignal, 'any')
    without(String.prototype, 'isWellFormed', 'toWellFormed')
    without(Set.prototype, 'union', 'intersection', 'difference', 'symmetricDifference',
        'isSubsetOf', 'isSupersetOf', 'isDisjointFrom')
    without(globalThis.Iterator?.prototype, 'map', 'filter', 'take', 'drop', 'flatMap',
        'reduce', 'toArray', 'forEach', 'some', 'every', 'find')
    without(Element.prototype, 'checkVisibility', 'setHTMLUnsafe', 'getHTML')
    without(Document.prototype, 'adoptedStyleSheets', 'caretPositionFromPoint')
    without(ShadowRoot.prototype, 'adoptedStyleSheets')
    without(globalThis, 'CSSStyleSheet', 'Highlight', 'OffscreenCanvas', 'requestIdleCallback',
        'scheduler')
}`

export const launchChrome = async given => {
    const chromePath = given ?? process.env.CHROME ?? [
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
        // Tabs that run side by side all count as the one in front.
        '--disable-background-timer-throttling', '--disable-renderer-backgrounding',
        '--disable-backgrounding-occluded-windows',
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

    const openTab = async url => {
        const { targetId } = await send('Target.createTarget', { url: 'about:blank', newWindow: true })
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
        await call('Page.enable')
        await call('Page.addScriptToEvaluateOnNewDocument', { source: asOldestWebKit })
        await call('Page.navigate', { url })
        return {
            errors,
            run: async expression => {
                const r = await call('Runtime.evaluate', {
                    expression, awaitPromise: true, returnByValue: true, userGesture: true,
                })
                if (r.exceptionDetails) {
                    throw new Error(r.exceptionDetails.exception?.description ?? r.exceptionDetails.text)
                }
                return r.result.value
            },
            picture: async () => Buffer.from(
                (await call('Page.captureScreenshot', { format: 'png' })).data, 'base64'),
            resize: width => call('Emulation.setDeviceMetricsOverride', {
                width, height: 844, deviceScaleFactor: 2, mobile: true,
            }),
            close: async () => {
                listeners.delete(onEvent)
                await send('Target.closeTarget', { targetId })
            },
        }
    }
    const quit = async () => {
        socket.close()
        chrome.kill()
        // Chrome may hold the profile for a moment after being told to quit.
        await new Promise(r => setTimeout(r, 300))
        try { rmSync(profile, { recursive: true, force: true }) } catch {}
    }
    return { openTab, quit }
}

export const launchWebKit = async dir => {
    process.env.PLAYWRIGHT_BROWSERS_PATH = resolve(dir, 'browsers')
    // It would look for missing system libraries with a tool of its own.
    process.env.PLAYWRIGHT_SKIP_VALIDATE_HOST_REQUIREMENTS = '1'
    const { webkit } = createRequire(import.meta.url)(resolve(dir, 'node_modules/playwright-core'))
    const browser = await webkit.launch()
    const openTab = async url => {
        const context = await browser.newContext({
            viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true,
        })
        await context.addInitScript(asOldestWebKit)
        const tab = await context.newPage()
        const errors = []
        tab.on('pageerror', e => errors.push(e.stack || String(e)))
        await tab.goto(url)
        return {
            errors,
            // As JSON, like Chrome's answers: a value that is undefined is left out.
            run: async expression => JSON.parse(await tab.evaluate(`(async () => JSON.stringify(await ${expression}) ?? 'null')()`)),
            picture: () => tab.screenshot(),
            resize: width => tab.setViewportSize({ width, height: 844 }),
            close: () => context.close(),
        }
    }
    return { openTab, quit: () => browser.close() }
}
