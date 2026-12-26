export const params = new URLSearchParams(location.search)
export const inApp = params.has('app')
export const platformReady = inApp
    ? new Promise(resolve => {
        if (globalThis.flutter_inappwebview?.callHandler) resolve()
        else addEventListener('flutterInAppWebViewPlatformReady', resolve, { once: true })
    })
    : Promise.resolve()
globalThis.__messages = []

let lastActivity = ''

export const post = async (type, data = {}) => {
    const message = { ...data, type }
    if (!inApp) {
        globalThis.__messages.push(message)
        if (type !== 'relocate') console.log('[reader]', type, data)
        return globalThis.__answer?.(message) ?? null
    }
    await platformReady
    if (type !== 'stall') lastActivity = type
    return globalThis.flutter_inappwebview.callHandler('reader', message)
}

export const report = (where, e) => post('error', {
    message: `${where}: ${e?.message ?? e}`,
    stack: String(e?.stack ?? '').slice(0, 1500),
})
addEventListener('error', e => {
    // Benign: the layout settled over two frames.
    if (/ResizeObserver loop/.test(e.message)) return
    report('error', e.error ?? e.message)
})
addEventListener('unhandledrejection', e => report('promise', e.reason))

// A page busy for seconds looks frozen, so each stall is logged.
let tick = performance.now()

setInterval(() => {
    const now = performance.now()
    if (!document.hidden && now - tick > 2000)
        post('stall', { ms: Math.round(now - tick), last: lastActivity })
    tick = now
}, 500)
document.addEventListener('visibilitychange', () => { tick = performance.now() })

export const active = name => { lastActivity = name }
