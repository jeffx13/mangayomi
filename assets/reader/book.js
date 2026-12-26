import { makeBook } from './foliate/view.js'
import {
    addAnnotation, annotations, drawSection, onDrawAnnotation, onShowAnnotation,
} from './annotations.js'
import { post, report } from './app.js'
import { bookEl, toBase64 } from './dom.js'
import { onLink } from './footnotes.js'
import {
    applyLayout, applyStyles, resetStyles, setOptions, translate, translations,
} from './look.js'
import { goToPlace, markPlace, placeOf, resetPlaces, sectionIdOf } from './places.js'
import { onPageMoved, onRelocate, sendRelocate, setTicks } from './position.js'
import { kind, options, setKind, setView, view } from './state.js'
import { forgetWroteDown, isChinese, wroteDown } from './styles.js'
import { onLoad } from './touch.js'
import { autoScroll, changed, touched } from './turns.js'
import { ttsClear, ttsMoving } from './voice.js'
import { mayBeVertical, takesVertical } from './vertical.js'
import { makeWebBook } from './web-book.js'

const tocOf = items => (items ?? []).map(({ label, href, subitems }) => ({
    label: (label ?? '').trim(), href: href ?? '',
    ...(subitems?.length ? { subitems: tocOf(subitems) } : {}),
}))

const firstPages = () => {
    const pages = view.book.pageList ?? []
    const out = new Map()
    for (const item of pages) {
        try {
            const resolved = view.book.resolveHref(item.href)
            const index = resolved?.index
            if (index != null && !out.has(index)) out.set(index, item.label)
        } catch {}
    }
    return out
}

export const open = async book => {
    try {
        await openBook(book)
    } catch (e) {
        post('failed', { message: String(e?.message ?? e), name: e?.name ?? '' })
    }
}

const openBook = async ({ url, sections, title, language, position, textStart,
    annotations: list, options: next } = {}) => {
    setKind(sections ? 'web' : 'book')
    autoScroll.stop()
    translations.reset()
    if (view) { ttsClear(); view.close(); view.remove() }
    resetPlaces()
    annotations.clear()
    resetStyles()
    forgetWroteDown()
    setView(document.createElement('foliate-view'))
    bookEl.replaceChildren(view)
    view.addEventListener('relocate', onRelocate)
    view.addEventListener('load', onLoad)
    view.addEventListener('link', onLink)
    view.addEventListener('external-link', e => {
        e.preventDefault()
        if (!options.locked) post('external', { href: e.detail.href })
    })
    view.addEventListener('draw-annotation', onDrawAnnotation)
    view.addEventListener('show-annotation', onShowAnnotation)
    view.addEventListener('create-overlay', e => drawSection(e.detail.index))
    setOptions(next)
    const made = kind === 'web'
        ? makeWebBook({ sections, title, language }) : await makeBook(url)
    // Written down the page, its pages follow each other to the left.
    if (options.vertical && !options.horizontal && made.rendition?.layout !== 'pre-paginated'
        && mayBeVertical(String([made.metadata?.language ?? ''].flat()[0]),
            JSON.stringify(made.metadata?.title ?? ''))) made.dir = 'rtl'
    await view.open(made)
    // The view's relocate event lacks the reason and the section fraction.
    view.renderer.addEventListener('relocate', onPageMoved)
    view.renderer.addEventListener('scroll', () => { if (!ttsMoving) touched() })
    // Sections loaded beside the page may be there to look at now.
    view.renderer.addEventListener('stabilized', () => changed('room'))
    applyLayout()
    applyStyles()
    translate()

    const { book } = view
    const fractions = view.getSectionFractions()
    const ticks = []
    const places = [] // each tick's section and where in it
    const tick = (items, depth) => {
        for (const item of items ?? []) {
            try {
                const { index, anchor } = book.resolveHref?.(item.href) ?? {}
                if (index != null && fractions[index] != null) {
                    ticks.push({ f: fractions[index], label: item.label?.trim() ?? '', depth, href: item.href })
                    places.push({ tick: ticks.at(-1), index, anchor })
                }
            } catch {}
            if (depth < 1) tick(item.subitems, depth + 1)
        }
    }
    tick(book.toc, 0)
    setTicks(ticks)

    // A place that no longer resolves opens the start instead.
    try {
        const place = await placeOf(position)
        if (place) await goToPlace(place)
        else await view.init({ showTextStart: !!textStart })
        if (position?.mark) markPlace(position)
    } catch (e) {
        report('position', e)
        await view.init({ showTextStart: true })
    }
    // Only a page shown says that the book is written down it by itself.
    if (wroteDown) applyLayout()
    for (const a of list ?? []) {
        try { addAnnotation(a) } catch (e) { report('annotation', e) }
    }

    const pages = firstPages()
    const withPages = items => items.map(item => {
        let page
        try {
            const index = book.resolveHref?.(item.href)?.index
            page = index == null ? undefined : pages.get(index)
        } catch {}
        return { ...item, ...(page ? { page } : {}),
            ...(item.subitems ? { subitems: withPages(item.subitems) } : {}) }
    })
    const metadata = book.metadata ?? {}
    const author = Array.isArray(metadata.author)
        ? metadata.author.map(a => a?.name ?? a).join(', ')
        : metadata.author?.name ?? metadata.author ?? ''
    const pageList = book.pageList ?? []
    post('opened', {
        toc: withPages(tocOf(book.toc)),
        ticks,
        sections: book.sections.length,
        title: typeof metadata.title === 'string' ? metadata.title : '',
        author: typeof author === 'string' ? author : '',
        language: view.language?.canonical ?? '',
        chinese: isChinese(),
        takesVertical: !view.isFixedLayout && takesVertical(),
        // By its own styles, or as its pages are ordered.
        vertical: wroteDown || takesVertical() && book.dir === 'rtl' && !options.vertical,
        dir: book.dir ?? 'ltr',
        fixedLayout: view.isFixedLayout,
        lastPage: pageList.at(-1)?.label ?? null,
        sectionIds: book.sections.map((_, i) => sectionIdOf(i)),
        sectionHrefs: book.sections.map(s => s?.id ?? ''),
        linear: book.sections.map(s => s?.linear !== 'no'),
        starts: fractions,
    })
    placeTicks(places, view)
}

/** By the share of the section's text before each. */
const placeTicks = async (places, opened) => {
    const fractions = opened.getSectionFractions()
    const bySection = new Map()
    for (const p of places) bySection.set(p.index, [...bySection.get(p.index) ?? [], p])
    let moved = false
    for (const [index, items] of bySection) {
        if (items.length < 2) continue
        try {
            const doc = await opened.book.sections[index].createDocument()
            if (view !== opened) return
            const walker = doc.createTreeWalker(doc.body ?? doc.documentElement, NodeFilter.SHOW_TEXT)
            const nodes = [], before = []
            let total = 0
            for (let node = walker.nextNode(); node; node = walker.nextNode()) {
                nodes.push(node)
                before.push(total)
                total += node.data.length
            }
            const width = (fractions[index + 1] ?? fractions[index]) - fractions[index]
            for (const place of items) {
                let at = place.anchor?.(doc)
                if (at instanceof Range) at = at.startContainer
                if (!at?.nodeType || !total) continue
                // The first text at or after the anchor
                let low = 0, high = nodes.length
                while (low < high) {
                    const mid = (low + high) >> 1
                    if (at.compareDocumentPosition(nodes[mid]) & Node.DOCUMENT_POSITION_PRECEDING) low = mid + 1
                    else high = mid
                }
                const f = fractions[index] + (before[low] ?? total) / total * width
                if (f !== place.tick.f) {
                    place.f = f
                    moved = true
                }
            }
        } catch {}
    }
    if (!moved || view !== opened) return
    const ticks = places.map(p => ({ ...p.tick, f: p.f ?? p.tick.f }))
    setTicks(ticks)
    post('ticks', { ticks })
    // What is left of the chapter is known only now.
    if (opened.lastLocation) sendRelocate(opened.lastLocation)
}

/** Foliate can't read a Kindle's or FB2's metadata. */
export const details = async () => {
    const blob = await view.book.getCover?.()
    let cover = null
    if (blob) cover = await toBase64(blob)
    return { cover }
}
