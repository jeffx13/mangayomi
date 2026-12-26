import {
    addAnnotation, annotationRange, colors, highlight, removeAnnotation,
} from './annotations.js'
import { post } from './app.js'
import { menu, onScreen, outerRect } from './dom.js'
import { closeNote, inNote } from './footnotes.js'
import {
    closeLookup, isLookedUp, keepLookup, lookUp, lookup, lookupEnding, markLookup, tryOr,
} from './lookup.js'
import { options, view } from './state.js'
import { textFrom } from './text-index.js'
import { copyText, hasWords, isShort, isWord, langOf, selectionText, sentenceOf } from './text.js'
import { changed } from './turns.js'

export let selectionCleared = -Infinity

export const dropSelection = () => {
    for (const { doc } of view?.renderer?.getContents() ?? [])
        doc?.getSelection()?.removeAllRanges()
    hideMenu()
    closeNote()
}

let selectionTimer

let menuFor = null // { doc, index, range } or { annotation, range }

// On iOS a tap on the menu can clear the book's selection; that should not
// close the card.
let menuTapAt = -Infinity

let touchDownAt = -Infinity

let touchUpAt = -Infinity

const onSelection = (doc, index) => {
    clearTimeout(selectionTimer)
    const collapsed = doc.getSelection()?.isCollapsed ?? true
    // Keep the card while a new selection is being made.
    if (lookup && !collapsed) keepLookup()
    selectionTimer = setTimeout(() => {
        if (options.locked) return
        const sel = doc.getSelection()
        if (!sel || sel.isCollapsed || sel.rangeCount === 0 || !sel.toString().trim()) {
            if (lookup?.doc === doc && performance.now() - menuTapAt < 1000) {
                markLookup()
                return
            }
            if (menuFor?.doc === doc) {
                hideMenu()
                selectionCleared = performance.now()
            }
            // A tap that clears the selection may fire no click or touch, and a long press on
            // another word clears it before it selects.
            if (lookup?.doc === doc && !lookup.held)
                lookupEnding(touchDownAt > touchUpAt ? 1200 : 100)
            return
        }
        // Clone it: the selection's range is live.
        const range = sel.getRangeAt(0).cloneRange()
        const text = selectionText(range)
        if (lookup || (options.instantLookup && isWord(text))) lookUp(doc, index, range)
        else if (hasWords(text) && isShort(text)) {
            post('prefetch', { text, lang: langOf(doc), ...tryOr(() => sentenceOf(range), { context: text, contextAt: 0 }) })
        }
        showSelectionMenu(doc, index, range)
    }, lookup && !collapsed ? 400 : 140)
}

const menuRow = (...buttons) => {
    const div = document.createElement('div')
    div.className = 'row'
    div.append(...buttons)
    return div
}

export const button = (label, action, cls) => {
    const b = document.createElement('button')
    b.type = 'button'
    b.textContent = label
    if (cls) b.className = cls
    // iOS gives its selection handles the touches around them, and a tap takes the
    // selection and the menu before its click.
    const press = on => b.classList.toggle('pressed', on)
    b.addEventListener('touchstart', e => { e.preventDefault(); press(true) }, { passive: false })
    b.addEventListener('touchmove', ({ changedTouches: [t] }) =>
        press(b.contains(document.elementFromPoint(t.clientX, t.clientY))), { passive: true })
    b.addEventListener('touchcancel', () => press(false))
    b.addEventListener('touchend', e => {
        e.preventDefault()
        if (!b.classList.contains('pressed')) return
        press(false)
        action()
    })
    // Keep focus, and so the book's selection, off the menu.
    b.addEventListener('pointerdown', e => {
        e.preventDefault()
        menuTapAt = performance.now()
    })
    b.addEventListener('mousedown', e => e.preventDefault())
    b.addEventListener('click', e => { e.preventDefault(); action() })
    return b
}

const place = (rects, gap = 10, under = false) => {
    menu.hidden = false
    // A fixed menu shrinks to the room right of its old left edge.
    menu.style.left = '0'
    menu.style.top = '0'
    const m = menu.getBoundingClientRect()
    const first = rects[0], last = rects.at(-1)
    // In columns the last line need not be the lowest.
    const all = [...rects]
    const high = Math.min(...all.map(r => r.top)), low = Math.max(...all.map(r => r.bottom))
    const top = options.insets.top + 4
    const bottom = innerHeight - options.insets.bottom - 4
    const places = [high - m.height - gap, low + gap]
    const y = (under ? places.reverse() : places).find(y => y >= top && y + m.height <= bottom)
        ?? Math.max(top, (high + low - m.height) / 2)
    const cx = (Math.min(first.left, last.left) + Math.max(first.right, last.right)) / 2
    const x = Math.min(Math.max(8, cx - m.width / 2), innerWidth - m.width - 8)
    menu.style.left = `${Math.round(x)}px`
    menu.style.top = `${Math.round(y)}px`
}

const showSelectionMenu = (doc, index, range) => {
    const l = options.labels
    const text = selectionText(range)
    const noted = inNote(doc)
    menuFor = { doc, index, range }
    menu.classList.remove('stack')
    // An open card needs no button, and punctuation has nothing to look up.
    const forCard = hasWords(text) && !isLookedUp(doc, range)
    menu.replaceChildren(...[
        button(l.copy, () => {
            post('copy', { text: copyText(range) })
            closeLookup()
            clearSelection(doc)
        }),
        // A passage is for translating, which is all its card does.
        forCard && button(isShort(text) ? l.lookup : l.translate, () => lookUp(doc, index, range)),
        forCard && button(l.ask, () => lookUp(doc, index, range, { ask: true })),
        !noted && button(l.highlight, () => {
            const a = highlight(doc, index, range)
            closeLookup()
            clearSelection(doc)
            if (a) showAnnotationMenu(a)
        }),
        !noted && l.readAloud && hasWords(text) && button(l.readAloud, () => {
            post('readFrom', { index, ...textFrom(doc, range.startContainer, range.startOffset) })
            closeLookup()
            clearSelection(doc)
        }),
    ].filter(Boolean))
    placeMenu()
    // The app's bars would cover it.
    post('menu')
}

/** Null while their chapter is not loaded. */
const menuRange = () => {
    try {
        return menuFor.range ?? annotationRange(menuFor.annotation)
    } catch {
        return null
    }
}

const placeMenu = () => {
    const range = menuRange()
    const rects = [...range?.getClientRects() ?? []].filter(r => r.width || r.height)
        .map(r => outerRect(range.startContainer.ownerDocument, r))
    const [first, last] = [rects[0], rects.at(-1)]
    if (menuFor.annotation) {
        const middle = { left: innerWidth / 2, right: innerWidth / 2, top: innerHeight / 2, bottom: innerHeight / 2 }
        place([first ?? middle, last ?? middle])
    } else if (first) {
        fitRows()
        // Clear of iOS's selection handles, and of the card, which lies over
        // the other half of the screen.
        place([first, last], 24, !!lookup && options.lookupEdge !== 'bottom'
            && first.top + last.bottom > innerHeight)
    }
}

const fitRows = () => {
    const buttons = [...menu.querySelectorAll('button')]
    menu.classList.remove('stack')
    menu.replaceChildren(...buttons)
    menu.hidden = false
    // As in place(), so the width is measured with the whole screen free.
    menu.style.left = '0'
    menu.style.top = '0'
    if (menu.scrollWidth <= menu.clientWidth) return
    const widths = buttons.map(b => b.offsetWidth)
    const width = list => list.reduce((a, b) => a + b, 0)
    // No button alone on its row where there are enough for two on each.
    const least = buttons.length < 4 ? 1 : 2
    let cut = least, widest = Infinity
    for (let i = least; i <= buttons.length - least; i++) {
        const w = Math.max(width(widths.slice(0, i)), width(widths.slice(i)))
        if (w <= widest) [cut, widest] = [i, w]
    }
    menu.classList.add('stack')
    menu.replaceChildren(menuRow(...buttons.slice(0, cut)), menuRow(...buttons.slice(cut)))
}

/** A late picture, say, settles the page by itself. */
export const settleMenu = () => {
    // A footnote's words lie over the page.
    if (menu.hidden || inNote(menuFor.doc)) return
    const range = menuRange()
    if (range && onScreen(range.startContainer.ownerDocument, range)) placeMenu()
    else hideMenu()
}

const clearSelection = doc => {
    doc.getSelection()?.removeAllRanges()
    hideMenu()
    selectionCleared = performance.now()
}

export const hideMenu = () => {
    if (!menu.hidden) changed('shown')
    menu.hidden = true
    menu.classList.remove('stack')
    menuFor = null
}

export const showAnnotationMenu = (a, { range } = {}) => {
    const l = options.labels
    const update = change => {
        Object.assign(a, change, { updated: Date.now() })
        addAnnotation(a)
        post('annotation', { op: 'update', annotation: a })
        // Remember the style for the next highlight.
        options.highlightColor = a.color
        options.highlightUnderline = a.underline
        post('highlightStyle', { color: a.color, underline: a.underline })
        showAnnotationMenu(a)
    }
    const editNote = () => { hideMenu(); post('note', { annotation: a }) }
    menuFor = { annotation: a, range }
    menu.replaceChildren(
        // A preview of the note.
        ...(a.note ? [button(a.note, editNote, 'preview')] : []),
        menuRow(
            ...Object.keys(colors).map(name => {
                const b = button('', () => update({ color: name, underline: false }),
                    `swatch${a.color === name && !a.underline ? ' on' : ''}`)
                b.style.setProperty('--c', colors[name])
                b.setAttribute('aria-label', l.colors?.[name] ?? name)
                b.setAttribute('aria-pressed', String(a.color === name && !a.underline))
                return b
            }),
            (() => {
                const b = button('U', () => update({ underline: !a.underline }), `underline${a.underline ? ' on' : ''}`)
                b.setAttribute('aria-label', l.underline)
                b.setAttribute('aria-pressed', String(!!a.underline))
                return b
            })(),
        ),
        menuRow(
            button(l.note, editNote),
            button(l.copy, () => {
                hideMenu()
                let r = range
                try { r ??= annotationRange(a) } catch {}
                post('copy', { text: r ? copyText(r) : a.text })
            }),
            button(l.delete, () => {
                hideMenu()
                removeAnnotation(a.id)
                post('annotation', { op: 'delete', annotation: { ...a, deleted: true, updated: Date.now() } })
            }),
        ),
    )
    menu.classList.add('stack')
    placeMenu()
}

export const bindSelection = (doc, index) => {
    doc.addEventListener('selectionchange', () => onSelection(doc, index))
    doc.addEventListener('touchstart', () => { touchDownAt = performance.now() }, { passive: true })
    doc.addEventListener('touchend', () => { touchUpAt = performance.now() }, { passive: true })
    doc.addEventListener('contextmenu', e => e.preventDefault())
}

export const clearedSelection = () => { selectionCleared = performance.now() }
