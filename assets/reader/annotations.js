import { Overlayer } from './foliate/overlayer.js'
import { post, report } from './app.js'
import { pagePoint } from './dom.js'
import { showAnnotationMenu } from './menu.js'
import { inSection, sectionIdOf, sectionOf, toFull, toStored } from './places.js'
import { sendRelocate } from './position.js'
import { kind, options, view } from './state.js'
import { textIndexOf, textOffsetAt, textRange } from './text-index.js'
import { copyText, rangeText, squash } from './text.js'
import { edgeAt } from './touch.js'
import { linesOf } from './vertical.js'

export const colors = {
    yellow: '#ffd60a', green: '#30d158', blue: '#64b5ff',
    pink: '#ff6fae', purple: '#bf8cff',
}

export const annotations = new Map() // full CFI -> annotation
// Never, not the page's first moment: a tap then would be swallowed.
export let lastTapOnAnnotation = -Infinity

export const bookmarksHere = (range, index) => {
    const found = []
    if (!range) return found
    for (const a of annotations.values()) {
        if (a.kind !== 'bookmark') continue
        try {
            const { index: i, anchor } = view.resolveCFI(toFull(a.cfi, a.index))
            if (i !== index) continue
            const point = anchor(range.startContainer.ownerDocument)
            const at = point?.startContainer ? point : null
            if (!at) continue
            // On this page: at or after its start and before its end.
            if (range.compareBoundaryPoints(Range.START_TO_START, at) <= 0
                && range.compareBoundaryPoints(Range.START_TO_END, at) > 0) found.push(a.id)
        } catch {}
    }
    return found
}

const newId = () => Array.from(crypto.getRandomValues(new Uint8Array(12)),
    b => (b % 36).toString(36)).join('')

/** The page shown, printed or counted; a web novel has none. */
const pageHere = () => {
    const at = view.lastLocation
    const page = at?.pageItem?.label
        ?? (kind === 'web' || !at?.location ? null : at.location.current + 1)
    return page == null ? {} : { page: `${page}` }
}

const newHighlight = (index, range) => {
    const cfi = view.getCFI(index, range)
    const now = Date.now()
    return {
        id: newId(), kind: 'highlight', cfi: toStored(cfi, index, range), index,
        sectionId: sectionIdOf(index),
        text: squash(copyText(range)),
        color: options.highlightColor, underline: options.highlightUnderline,
        note: '', created: now, updated: now, ...pageHere(),
    }
}

const sameHighlight = a => {
    const full = toFull(a.cfi, a.index)
    return [...annotations.values()].find(x => x.kind === 'highlight' && x.id !== a.id
        && toFull(x.cfi, x.index) === full)
}

export const highlight = (doc, index, range) => {
    const a = newHighlight(index, range)
    const there = sameHighlight(a)
    if (there) return there
    addAnnotation(a)
    post('annotation', { op: 'add', annotation: a })
    return a
}

export const addAnnotation = a => {
    if (a.deleted) return
    a.cfi = inSection(a.cfi, a.sectionId)
    const full = toFull(a.cfi, a.index)
    if (!full) return
    for (const [key, old] of annotations) if (old.id === a.id) {
        annotations.delete(key)
        if (old.kind === 'highlight') view.deleteAnnotation({ value: key })
    }
    annotations.set(full, a)
    if (a.kind === 'highlight') view.addAnnotation({ value: full })
}

/** foliate keeps none for a section off screen, and each load makes a new overlay. */
export const drawSection = index => {
    for (const [key, a] of annotations) {
        if (a.kind === 'highlight' && sectionOf(key) === index) view.addAnnotation({ value: key })
    }
}

export const removeAnnotation = id => {
    for (const [key, a] of annotations) if (a.id === id) {
        annotations.delete(key)
        if (a.kind === 'highlight') view.deleteAnnotation({ value: key })
    }
}

const bare = text => text.replace(/[\s\u00AD\u200B\u2060\uFEFF]/g, '')

/** The words may have been saved with or without ruby readings. */
const holds = (range, text) => {
    const want = bare(text)
    return bare(range.toString()) === want || bare(rangeText(range)) === want
}

const nearestRange = (doc, range, text) => {
    const found = textIndexOf(doc)
    const gap = '[ \\u00AD\\u200B\\u2060\\uFEFF]*'
    const pattern = new RegExp(Array.from(bare(text), c => c.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join(gap), 'g')
    const at = range ? textOffsetAt(found, range.startContainer, range.startOffset) : Infinity
    let before = null, after = null
    for (let m; (m = pattern.exec(found.text));) {
        pattern.lastIndex = m.index + 1
        if (m.index < at) before = m
        else {
            after = m
            break
        }
    }
    const best = !before ? after : !after ? before : at - before.index <= after.index - at ? before : after
    return best && textRange(doc, found, best.index, best.index + best[0].length)
}

const moveHighlight = (a, doc, range) => {
    try {
        const found = nearestRange(doc, range, a.text)
        if (!found) return true
        const cfi = toStored(view.getCFI(a.index, found), a.index, found)
        if (cfi === a.cfi) return false
        Object.assign(a, { cfi, updated: Date.now() })
        addAnnotation(a)
        post('annotation', { op: 'update', annotation: a })
        return true
    } catch (e) {
        report('highlight', e)
        return false
    }
}

export const onDrawAnnotation = e => {
    const { draw, annotation, doc, range } = e.detail
    if (annotation.search) return drawHit(draw, annotation.current, linesOf(doc))
    const a = annotations.get(annotation.value)
    if (!a) return
    if (kind === 'web' && a.kind === 'highlight' && a.text && !(range && holds(range, a.text))
        && moveHighlight(a, doc, range)) return
    if (!range) return
    const color = colors[a.color] ?? colors.yellow
    const mark = a.underline ? Overlayer.underline : Overlayer.highlight
    draw(a.note ? withNoteDot(mark) : mark,
        { ...linesOf(doc), ...a.underline ? { color, width: 3, padding: 2 } : { color } })
}

const drawHit = (draw, current, lines) => {
    const color = options.theme.link
    if (!current) return draw(Overlayer.outline, { ...lines, color, width: 2, padding: 2 })
    draw((rects, o) => {
        const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
        const fill = Overlayer.highlight(rects, o)
        fill.style.opacity = '.4'
        g.append(fill, Overlayer.outline(rects, { ...o, width: 3 }))
        return g
    }, { ...lines, color, padding: 2 })
}

const withNoteDot = mark => (rects, opts) => {
    const svg = 'http://www.w3.org/2000/svg'
    const g = document.createElementNS(svg, 'g')
    g.append(mark(rects, opts))
    const last = rects.at(-1)
    if (last) {
        const dot = document.createElementNS(svg, 'circle')
        dot.setAttribute('cx', last.right + 4)
        dot.setAttribute('cy', last.top + 3)
        dot.setAttribute('r', 3.5)
        dot.setAttribute('fill', opts.color)
        g.append(dot)
    }
    return g
}

export const onShowAnnotation = ({ detail: { value, range, tap } }) => {
    const a = annotations.get(value)
    // At the edges the tap turns the page.
    if (!a || options.locked
        || edgeAt(pagePoint(range.startContainer.ownerDocument, tap).x)) return
    lastTapOnAnnotation = performance.now()
    showAnnotationMenu(a, { range })
}

/** Null while its chapter is not loaded. */
export const annotationRange = a => {
    const { index, anchor } = view.resolveCFI(toFull(a.cfi, a.index))
    const doc = view.renderer.getContents().find(c => c.index === index)?.doc
    return doc ? anchor(doc) : null
}

export const toggleBookmark = () => {
    const loc = view.lastLocation
    if (!loc) return
    const index = loc.section?.current ?? sectionOf(loc.cfi)
    const here = bookmarksHere(loc.range, index)
    if (here.length) {
        for (const id of here) {
            const a = [...annotations.values()].find(x => x.id === id)
            removeAnnotation(id)
            post('annotation', { op: 'delete', annotation: { ...a, deleted: true, updated: Date.now() } })
        }
    } else {
        const range = loc.range
        const start = range?.cloneRange?.()
        start?.collapse(true)
        const cfi = start ? view.getCFI(index, start) : loc.cfi
        const now = Date.now()
        const a = {
            id: newId(), kind: 'bookmark', cfi: toStored(cfi, index, start), index,
            sectionId: sectionIdOf(index),
            text: (range?.toString() ?? '').replace(/\s+/g, ' ').trim().slice(0, 120),
            created: now, updated: now, ...pageHere(),
        }
        addAnnotation(a)
        post('annotation', { op: 'add', annotation: a })
    }
    sendRelocate(view.lastLocation)
}
