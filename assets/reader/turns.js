import { AutoScroll, wordCount } from './autoscroll.js'
import { post } from './app.js'
import { frameOf, loading, menu, note, pagePoint } from './dom.js'
import { lookup } from './lookup.js'
import { hideMenu } from './menu.js'
import { pinch } from './pinch.js'
import { relocations } from './position.js'
import { appCurl, kind, view } from './state.js'
import { plainText } from './text.js'
import { watchTurn } from './web-book.js'

export const touching = () => !!(fingers || lookup || pinch || curlDrag?.on || !menu.hidden || !note.hidden
    || !loading.hidden)

export const autoScroll = new AutoScroll({
    renderer: () => view?.renderer,
    section: () => {
        const middle = innerHeight / 2
        const contents = view.renderer.getContents()
        return (contents.find(({ doc }) => {
            const { top, bottom } = frameOf(doc).getBoundingClientRect()
            return top <= middle && bottom > middle
        }) ?? contents[0])?.doc
    },
    screen: () => {
        const range = view.lastLocation?.range
        const shown = range?.cloneContents?.()
        return {
            words: shown ? wordCount(plainText(shown)) : 0,
            picture: !!shown?.querySelector('img, svg, image, video'),
        }
    },
    page: () => view.renderer.page == null ? view.lastLocation?.cfi
        : `${view.renderer.primaryIndex}:${view.renderer.page}`,
    busy: touching,
    // As a tap at the edge turns, but leaving the app's bars alone.
    turn: () => appCurl()
        ? post('curl', { phase: 'tap', forward: true, rtl: view.book.dir === 'rtl' })
        : next(),
    ended: () => post('autoScroll', { on: false }),
})

let curlDrag = null

export let movedAt = -Infinity

export const onCurlStart = (e, doc) => {
    // A second finger ends the drag the app has been told about.
    if (curlDrag?.on) post('curl', { phase: 'cancel', ...curlDrag.last })
    curlDrag = null
    if (!appCurl() || e.touches.length !== 1 || lookup || !menu.hidden) return
    const p = pagePoint(doc, e.touches[0])
    curlDrag = { doc, start: p, last: p, at: performance.now(), v: 0, on: false }
}

export const onCurlMove = (e, doc) => {
    const d = curlDrag
    if (!d || d.doc !== doc) return
    const sel = doc.getSelection()
    if (sel && !sel.isCollapsed) {
        if (d.on) post('curl', { phase: 'cancel', ...d.last })
        curlDrag = null
        return
    }
    const p = pagePoint(doc, e.touches[0])
    const now = performance.now()
    if (!d.on) {
        // Sideways, and far enough not to be a tap or a press.
        const dx = p.x - d.start.x, dy = p.y - d.start.y
        if (Math.abs(dx) < 12 || Math.abs(dx) < Math.abs(dy) * 1.2) return
        d.on = true
        hideMenu()
        const rtl = view.book.dir === 'rtl'
        post('curl', { phase: 'start', ...d.start, forward: (dx < 0) !== rtl, rtl })
    }
    e.preventDefault()
    d.v = (p.x - d.last.x) / Math.max(1, now - d.at)
    d.last = p
    d.at = now
    post('curl', { phase: 'move', ...p })
}

export const onCurlEnd = (doc, cancelled) => {
    const d = curlDrag
    if (!d || d.doc !== doc) return
    curlDrag = null
    if (!d.on) return
    // A finger that rested before lifting has no flick.
    const v = performance.now() - d.at > 80 ? 0 : d.v
    post('curl', { phase: cancelled ? 'cancel' : 'end', ...d.last, v })
}

/** The look at a neighbouring page under way, which a touch or a turn ends. */
let peeking = null

/** How many fingers are on the page, which holds still under them. */
let fingers = 0

const pendingChanges = new Set()

/** The 'page' itself, what is 'shown' over it, or 'room' for one more picture. */
export const changed = what => {
    if (!appCurl() || pendingChanges.has(what)) return
    pendingChanges.add(what)
    queueMicrotask(() => {
        pendingChanges.delete(what)
        post('changed', { what })
    })
}

/** 'ok', 'none' (not laid out) or 'busy' (not the time). */
export const peek = async step => {
    const r = view?.renderer
    if (!appCurl() || !r || fingers || lookup || pinch || !menu.hidden || !note.hidden
        || !loading.hidden) return 'busy'
    const grab = () => post('grab')
    if (!step) return await grab() ? 'ok' : 'busy'
    if (!r.getPageTurnKey(step)) return 'none'
    peeking?.abort()
    const stop = peeking = new AbortController()
    // Shows that page, which the app covers, for as long as the picture takes.
    const seen = await r.previewPage(step > 0, grab, stop.signal)
    return seen?.value ? 'ok' : 'busy'
}

/** A [provisional] turn to a chapter still to be fetched is 'later'. */
export const turnNow = async (forward, provisional = false) => {
    movedAt = performance.now()
    peeking?.abort()
    hideMenu()
    if (forward && view.renderer.atEnd) {
        if (!provisional) post('end')
        return false
    }
    if (!forward && view.renderer.atStart) return false
    if (provisional && kind === 'web' && !view.renderer.getPageTurnKey(forward ? 1 : -1))
        return 'later'
    const moves = relocations
    const turn = forward ? watchTurn(1, view.next()) : watchTurn(-1, view.prev())
    // The curl lets go; the page turns by itself once the chapter is there.
    await (view.book.isFetching?.() ? Promise.race([turn, new Promise(r => setTimeout(r, 400))]) : turn)
    // Counted before painting, so a move from elsewhere has no time to count.
    const moved = relocations !== moves
    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))
    return moved
}

const atEndThen = async go => {
    if (view.renderer.atEnd) {
        post('end')
        return
    }
    await go()
}
export const next = () => {
    movedAt = performance.now()
    return atEndThen(() => watchTurn(1, view.next()))
}
export const prev = () => {
    movedAt = performance.now()
    return watchTurn(-1, view.prev())
}
export const goLeft = () => view.book.dir === 'rtl' ? next() : prev()
export const goRight = () => view.book.dir === 'rtl' ? prev() : next()

export const touched = () => { movedAt = performance.now() }
/** As if no hand had been on the page: the voice may move it at once. */
export const rested = () => { movedAt = -Infinity }
export const setFingers = count => { fingers = count }
export const stopPeeking = () => peeking?.abort()
