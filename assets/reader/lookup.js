import { Overlayer } from './foliate/overlayer.js'
import { post, report } from './app.js'
import { outerRect } from './dom.js'
import { inNote } from './footnotes.js'
import { clearedSelection, hideMenu } from './menu.js'
import { toStored } from './places.js'
import { options, view } from './state.js'
import { hasWords, langOf, selectionText, sentenceOf, wordsIn } from './text.js'
import { changed } from './turns.js'
import { linesOf } from './vertical.js'

// The words stay selected, or get a light mark once iOS clears the selection.
export let lookup = null

let lookupTimer
let lookupDeadline = Infinity

const LOOKUP_MARK = 'mg-lookup'

export const tryOr = (f, fallback) => {
    try {
        return f()
    } catch (e) {
        report('lookup', e)
        return fallback
    }
}

export const isLookedUp = (doc, range) => {
    if (lookup?.doc !== doc) return false
    try {
        return lookup.range.compareBoundaryPoints(Range.START_TO_START, range) === 0
            && lookup.range.compareBoundaryPoints(Range.END_TO_END, range) === 0
    } catch {
        return false
    }
}

export const lookUp = (doc, index, range, { ask = false } = {}) => {
    keepLookup()
    hideMenu()
    const text = selectionText(range)
    if (!hasWords(text)) return
    // iOS reselects the same words; the same word elsewhere is a new lookup.
    if (isLookedUp(doc, range)) return
    // An unloaded section throws, and must not leave a lookup without a card.
    const rects = tryOr(() => [...range.getClientRects()]
        .filter(r => r.width || r.height).map(r => outerRect(doc, r)), [])
    const { context, contextAt, paragraph } =
        tryOr(() => sentenceOf(range), { context: text, contextAt: 0, paragraph: text })
    // A note's words have no place in the book to come back to.
    const cfi = inNote(doc) ? null : tryOr(() => toStored(view.getCFI(index, range), index, range), null)
    unmarkLookup()
    lookup = { doc, text, range, marked: null }
    const top = rects[0]?.top, bottom = rects.at(-1)?.bottom
    post('lookup', {
        text, context, contextAt, paragraph,
        lang: langOf(doc),
        words: wordsIn(text),
        // Show the card on the other half of the screen, clear of the words.
        lower: rects.length > 0 && (top + bottom) / 2 > innerHeight / 2,
        top, bottom,
        index, cfi,
        // The card opens on Ask AI.
        ...(ask && { ask }),
    })
}

export const lookupEnding = ms => {
    const at = performance.now() + ms
    if (at >= lookupDeadline) return
    clearTimeout(lookupTimer)
    lookupDeadline = at
    lookupTimer = setTimeout(() => {
        lookupDeadline = Infinity
        if (!lookup) return
        endLookup()
        post('lookupClose')
    }, ms)
}

export const keepLookup = () => {
    clearTimeout(lookupTimer)
    lookupDeadline = Infinity
}

/** The app's keyboard takes the page's selection. */
export const holdLookup = () => {
    if (!lookup) return
    keepLookup()
    lookup.held = true
    hideMenu()
    markLookup()
    lookup.doc.getSelection()?.removeAllRanges()
}

// Stands in for the selection, which iOS clears.
export const markLookup = () => {
    if (!lookup || lookup.marked) return
    const overlayer = view.renderer.getContents().find(c => c.doc === lookup.doc)?.overlayer
    overlayer?.add(LOOKUP_MARK, lookup.range, Overlayer.highlight,
        { ...linesOf(lookup.doc), color: options.theme.link })
    lookup.marked = overlayer ?? null
    changed('shown')
}

const unmarkLookup = () => {
    lookup?.marked?.remove(LOOKUP_MARK)
    if (lookup) lookup.marked = null
}

export const endLookup = () => {
    keepLookup()
    unmarkLookup()
    if (lookup) changed('shown')
    const doc = lookup?.doc
    lookup = null
    doc?.getSelection()?.removeAllRanges()
    clearedSelection()
}

export const closeLookup = () => {
    if (!lookup) return
    endLookup()
    post('lookupClose')
}
