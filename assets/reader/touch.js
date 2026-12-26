import { lastTapOnAnnotation } from './annotations.js'
import { post } from './app.js'
import { menu, outerRect, pagePoint } from './dom.js'
import { closeNote } from './footnotes.js'
import { translations } from './look.js'
import { closeLookup, lookup, lookupEnding } from './lookup.js'
import { bindSelection, hideMenu, selectionCleared } from './menu.js'
import { onPinchEnd, onPinchMove, onPinchStart, zoomImage } from './pinch.js'
import { unmarkPlace } from './places.js'
import { appCurl, options, view } from './state.js'
import { markAlignment } from './styles.js'
import { applyGuide } from './guide.js'
import {
    goLeft, goRight, next, onCurlEnd, onCurlMove, onCurlStart, prev, setFingers, stopPeeking,
    touched,
} from './turns.js'
import { upright } from './vertical.js'
import { bindRetry } from './web-book.js'

export const onLoad = ({ detail: { doc, index } }) => {
    markAlignment(doc)
    upright(doc)
    applyGuide(doc)
    translations.load(doc)
    bindTouches(doc, doc)
    doc.addEventListener('keydown', onKey)
    bindSelection(doc, index)
    bindRetry(doc, index)
}

export const bindTouches = (target, doc) => {
    target.addEventListener('click', e => setTimeout(() => onTap(e, doc), 0))
    // A finger held while locked brings the padlock, and its click nothing.
    target.addEventListener('touchstart', e => {
        endPress()
        held = false
        if (!options.locked || e.touches.length !== 1) return
        const { clientX: x, clientY: y } = e.touches[0]
        press = {
            x, y,
            timer: setTimeout(() => {
                held = true
                post('locked')
            }, 500),
        }
    }, { passive: true })
    target.addEventListener('touchmove', e => {
        const { clientX: x, clientY: y } = e.touches[0]
        if (press && Math.hypot(x - press.x, y - press.y) > 10) endPress()
    }, { passive: true })
    for (const type of ['touchend', 'touchcancel'])
        target.addEventListener(type, endPress, { passive: true })
    // First, so that the others find the page where the finger sees it.
    target.addEventListener('touchstart', e => {
        setFingers(e.touches.length)
        stopPeeking()
    }, { passive: true })
    for (const type of ['touchend', 'touchcancel'])
        target.addEventListener(type, e => setFingers(e.touches.length), { passive: true })
    target.addEventListener('touchstart', e => onPinchStart(e, doc), { passive: true })
    // Before the paginator's and the curl's, which a pinch holds still.
    target.addEventListener('touchmove', e => onPinchMove(e, doc), { capture: true, passive: false })
    target.addEventListener('touchend', onPinchEnd, { passive: true })
    target.addEventListener('touchcancel', onPinchEnd, { passive: true })
    target.addEventListener('touchstart', e => onCurlStart(e, doc), { passive: true })
    target.addEventListener('touchmove', e => onCurlMove(e, doc), { passive: false })
    target.addEventListener('touchend', () => onCurlEnd(doc, false), { passive: true })
    target.addEventListener('touchcancel', () => onCurlEnd(doc, true), { passive: true })
    for (const type of ['touchstart', 'touchmove', 'touchend'])
        target.addEventListener(type, touched, { passive: true })
}

/** The press under way while locked, and whether it was held long enough. */
let press = null

let held = false

const endPress = () => {
    clearTimeout(press?.timer)
    press = null
}

/** A tap on such a picture shows the app's bars, as on the page. */
const isPage = (doc, img) => {
    const { left, right, top, bottom } = outerRect(doc, img.getBoundingClientRect())
    return view.isFixedLayout || !!navigator.maxTouchPoints
        && (right - left) * (bottom - top) > innerWidth * innerHeight * 0.6
}

/** Scrolled, a tap never moves the text. */
export const edgeAt = x => options.taps === 'none' || options.view === 'scrolled' ? null
    : x < innerWidth * 0.3 ? 'left' : x > innerWidth * 0.7 ? 'right' : null

/** Turns the page as a tap at [edge] does. */
const turnFrom = edge => {
    // A page turned from an edge hides the app's bars.
    post('edgeTap')
    if (appCurl()) {
        const rtl = view.book.dir === 'rtl'
        const forward = options.taps === 'forward' || (edge === 'right') !== rtl
        return post('curl', { phase: 'tap', forward, rtl })
    }
    if (options.taps === 'forward') return next()
    return edge === 'left' ? goLeft() : goRight()
}

const onTap = (e, doc) => {
    unmarkPlace()
    if (options.locked) {
        // A link or highlight under a held finger is nothing but page.
        if (held) return
        const edge = edgeAt(pagePoint(doc, e).x)
        return edge ? turnFrom(edge) : post('locked')
    }
    if (e.defaultPrevented) return
    if (e.target?.closest?.('a[href]')) return
    if (performance.now() - lastTapOnAnnotation < 400) return
    if (lookup) {
        // Wait for a second click that selects another word.
        lookupEnding(300)
        return
    }
    if (!menu.hidden || performance.now() - selectionCleared < 350) {
        hideMenu()
        return
    }
    const sel = doc.getSelection()
    if (sel && !sel.isCollapsed) return
    const edge = edgeAt(pagePoint(doc, e).x)
    if (!edge) {
        const img = e.target?.closest?.('img, image')
        if (img && !isPage(doc, img)) zoomImage(img)
        else post('chrome')
        return
    }
    return turnFrom(edge)
}

const onKey = e => {
    if (e.defaultPrevented) return
    // The app's own keys don't reach it while the page has the keyboard.
    if (e.altKey && e.key === 'ArrowLeft') { e.preventDefault(); post('back'); return }
    if (e.altKey) return
    const mod = e.ctrlKey || e.metaKey
    const scrolled = options.view === 'scrolled'
    if (mod && e.key === 'f') { e.preventDefault(); post('search'); return }
    if (mod) return
    // Like a tap, the first page-turn key closes the card.
    const turns = ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', ' ']
    if (lookup && turns.includes(e.key)) { e.preventDefault(); closeLookup(); return }
    switch (e.key) {
        case 'ArrowLeft': e.preventDefault(); goLeft(); break
        case 'ArrowRight': e.preventDefault(); goRight(); break
        case 'ArrowUp': if (!scrolled) { e.preventDefault(); prev() } break
        case 'ArrowDown': if (!scrolled) { e.preventDefault(); next() } break
        case 'PageUp': e.preventDefault(); prev(); break
        case 'PageDown': e.preventDefault(); next(); break
        case ' ': e.preventDefault(); e.shiftKey ? prev() : next(); break
        case 'Escape': hideMenu(); closeNote(); post('escape'); break
    }
}
addEventListener('keydown', onKey)
