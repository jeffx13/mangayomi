import { CHUNK_ATTRIBUTE } from './foliate/section-chunks.js'
import { Overlayer } from './foliate/overlayer.js'
import { post, report } from './app.js'
import { menu, note, onScreen, outerRect } from './dom.js'
import { lookup } from './lookup.js'
import { options, view } from './state.js'
import { textFrom, textIndexOf, textRange } from './text-index.js'
import { changed, movedAt, rested, stopPeeking } from './turns.js'
import { linesOf } from './vertical.js'

const TTS_MARK = 'mg-tts'
const TTS_WORD = 'mg-tts-word'
let ttsAt = null

export let ttsUnit = null

export let ttsAim = null

/** Until its place is on the screen again or the app calls ttsFollow. */
let ttsAway = false

export let ttsMoving = false

/** Not looked for again at its every word. */
let ttsLost = null

/** Multiplied into dark text on a light page, screened into light text on a dark. */
const drawWord = (rects, o) => {
    const g = Overlayer.highlight(rects, o)
    g.style.opacity = '.55'
    g.style.mixBlendMode = options.theme.dark ? 'screen' : 'multiply'
    return g
}

export const aimShown = () => !!ttsAim && onScreen(ttsAim.startContainer.ownerDocument, ttsAim)

export const setAway = away => {
    if (away === ttsAway) return
    ttsAway = away
    post('ttsAway', { away })
}

const mayFollow = () => !ttsAway && !ttsMoving && performance.now() - movedAt > 800
    && !lookup && menu.hidden && note.hidden

/** [before] tells a unit from the same words in another chunk. */
const findUnit = (found, [, text, start, before]) => {
    const all = found.text
    if (all.startsWith(before + text, start - before.length)) return { from: start, shared: Infinity, sure: true }
    let best = null
    for (let at = all.indexOf(text); at >= 0; at = all.indexOf(text, at + 1)) {
        let shared = 0
        while (shared < before.length && shared < at
            && all[at - 1 - shared] === before[before.length - 1 - shared]) shared++
        if (!best || shared > best.shared
            || (shared === best.shared && Math.abs(at - start) < Math.abs(best.from - start)))
            best = { from: at, shared, sure: shared >= Math.min(20, before.length, at) }
    }
    return best
}

const isChunk = doc => !!doc.querySelector(`[${CHUNK_ATTRIBUTE}]`)

export const anchorOf = at => doc => {
    const found = textIndexOf(doc)
    const there = findUnit(found, at)
    return there && (there.sure || !isChunk(doc))
        ? textRange(doc, found, there.from, there.from + 1) : null
}

const sameUnit = (a, b) => [0, 1, 2].every(i => a?.[i] === b?.[i])

const unitOnPage = at => {
    let best = null
    for (const { index, doc, overlayer } of view.renderer.getContents()) {
        if (index !== at[0] || !overlayer) continue
        const here = findUnit(textIndexOf(doc), at)
        if (here && (here.sure || !isChunk(doc)) && !(best?.shared >= here.shared))
            best = { doc, overlayer, ...here }
    }
    return best
}

export const eraseVoice = () => {
    if (ttsUnit) changed('shown')
    ttsUnit = null
    for (const { overlayer } of view?.renderer?.getContents() ?? []) {
        overlayer?.remove(TTS_MARK)
        overlayer?.remove(TTS_WORD)
    }
}

/** The voice may go on to another unit meanwhile. */
const moveToVoice = async move => {
    const at = ttsAt
    ttsMoving = true
    try {
        await move()
        // The move's own scroll event comes with the next frame.
        await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))
    } catch (e) {
        report('read aloud', e)
    }
    ttsMoving = false
    if (ttsAt) showVoice(sameUnit(ttsAt, at))
}

/** False when the unit is not on the page, whose section or chunk is then opened. */
export const showVoice = (moved = false) => {
    // Not before the book is open: the page may have been loaded again.
    if (!view?.renderer) return false
    // Where the voice is on the screen is asked of the page itself.
    stopPeeking()
    const at = ttsAt
    const [index, text, , , wordStart, wordEnd] = at
    const theme = `${options.theme.link}${options.theme.dark}`
    let u = ttsUnit
    if (!(u && u.theme === theme && sameUnit(u.at, at)
        && view.renderer.getContents().some(c => c.doc === u.doc && c.overlayer === u.overlayer))) {
        eraseVoice()
        const here = text ? unitOnPage(at) : null
        if (!here) {
            const loaded = view.renderer.getContents().filter(c => c.index === index)
            if (moved) ttsLost = at
            else if (text && !sameUnit(ttsLost, at) && mayFollow()
                && (!loaded.length || loaded.some(c => isChunk(c.doc)))) {
                const place = anchorOf(at)
                moveToVoice(async () => {
                    // In another chunk, unless the section has no such text.
                    if (loaded.length && !place(await view.book.sections[index].createDocument())) return
                    await view.renderer.goTo({ index, anchor: place })
                })
            }
            return false
        }
        try {
            here.overlayer.add(TTS_MARK, textRange(here.doc, textIndexOf(here.doc), here.from, here.from + text.length),
                Overlayer.highlight, { ...linesOf(here.doc), color: options.theme.link })
        } catch (e) {
            report('read aloud', e)
            return false
        }
        u = ttsUnit = { ...here, at, theme, word: null }
        changed('shown')
    }
    const { doc, overlayer, from } = u
    const found = textIndexOf(doc)
    const end = Math.min(wordEnd, text.length)
    const word = wordStart >= 0 && end > wordStart
        ? textRange(doc, found, from + wordStart, from + end) : null
    const key = word && `${wordStart}:${end}`
    if (key !== u.word) {
        u.word = key
        changed('shown')
        overlayer.remove(TTS_WORD)
        if (word) overlayer.add(TTS_WORD, word, drawWord,
            { ...linesOf(doc), color: options.theme.link })
    }
    ttsAim = word ?? textRange(doc, found, from, from + 1)
    if (onScreen(doc, ttsAim)) setAway(false)
    else if (!moved && mayFollow()) {
        const aim = ttsAim
        moveToVoice(async () => {
            const r = view.renderer
            // Scrolled to a preloaded section, the place is still reported in the old one.
            const own = r.getContents().find(c => c.index === r.primaryIndex)?.doc === doc
            if (own) await r.scrollToAnchor?.(aim, false)
            else await r.goTo({ index, anchor: aim })
            // Some lines above it, clear of the faded edge.
            if (r.scrolled && r.scrollProp === 'scrollTop') {
                const above = outerRect(doc, aim.getBoundingClientRect()).top - options.insets.top
                r.containerPosition -= Math.max(0, innerHeight * 0.15 - above)
            }
        })
    }
    return true
}

export const ttsMark = (index, text, start = 0, before = '', wordStart = -1, wordEnd = -1) => {
    ttsAt = [index, text, start, before, wordStart, wordEnd]
    return showVoice()
}

export const ttsLeave = () => setAway(true)

export const ttsFollow = () => {
    setAway(false)
    rested()
    ttsLost = null
    return !!ttsAt && showVoice()
}

export const ttsClear = () => {
    ttsAt = ttsAim = ttsLost = null
    ttsMoving = false
    setAway(false)
    eraseVoice()
}
export const textAt = () => {
    const range = view.lastLocation?.range
    const doc = range?.startContainer.ownerDocument
    const content = view.renderer.getContents().find(c => c.doc === doc)
    if (!content) return { index: -1, before: '', after: '' }
    return { index: content.index, ...textFrom(doc, range.startContainer, range.startOffset) }
}
