import { glossMoved } from './gloss.js'
import { bookmarksHere } from './annotations.js'
import { post } from './app.js'
import { bookEl } from './dom.js'
import { inNote } from './footnotes.js'
import { translations } from './look.js'
import { closeLookup, lookup } from './lookup.js'
import { hideMenu, settleMenu } from './menu.js'
import { sectionIdOf, sectionOf, toStored, unmarkPlace } from './places.js'
import { kind, options, view } from './state.js'
import { autoScroll } from './turns.js'
import { aimShown, setAway, ttsAim, ttsMoving } from './voice.js'
import { hideLoading } from './web-book.js'

let sectionFraction = 0

let pageShare = 0 // of the section, when paged
let lastReason = null
let shownPage = null // its section and number
let typed = null

/** The counted page gone to by its number is the one named: a screen holds parts
 * of several, and else is named by the first. */
export const namePage = page => { typed = { page } }

const locationOf = at => {
    if (!at || !typed) return at ?? null
    // Scrolled, the page last on the screen is not known, only that it stays.
    typed.first ??= at.current
    if (typed.first !== at.current && !(typed.page >= at.current && typed.page <= at.next)) typed = null
    return typed ? { ...at, current: typed.page } : at
}

export const onRelocate = e => {
    const d = e.detail
    autoScroll.relocated()
    const r = view.renderer
    translations.moved(`${r.primaryIndex}:${r.scrolled
        ? Math.floor(Math.abs(r.containerPosition) / innerHeight) : r.page}`)
    hideLoading()
    glossMoved()
    // The looked-up words' section is gone: so is their card.
    if (lookup && !inNote(lookup.doc) && !view.renderer.getContents().some(c => c.doc === lookup.doc)) closeLookup()
    // The renderer's relocate, which has the section fraction, comes after.
    queueMicrotask(() => sendRelocate(d, lastReason))
}

export const textBytes = new WeakMap()

/** An EPUB's sizes count bytes at 1600 a minute; a web book's rest is unknown. */
const webTime = index => {
    const doc = view.renderer.getContents().find(c => c.index === index)?.doc
    if (!doc?.body) return null
    if (!textBytes.has(doc)) textBytes.set(doc, new TextEncoder().encode(doc.body.textContent).length)
    const bytes = textBytes.get(doc)
    return bytes ? { section: bytes * (1 - sectionFraction) / 1600, total: null } : null
}

let tickFractions = []

/** A chapter may span files or share one, so its end is not the section's. */
const chapterLeft = (d, index, pages, page, sections) => {
    const pagesLeft = pages ? Math.max(0, pages - page - 1) : null
    const start = sections[index], after = sections[index + 1]
    const total = d.time?.total
    const fraction = d.fraction ?? 0
    if (start == null || after == null || typeof total !== 'number') {
        return { time: d.time ?? null, pagesLeft }
    }
    // An item that starts where the page ends belongs to the next page.
    const end = tickFractions.length ? tickFractions.find(x => x > fraction - 1e-9) ?? 1 : after
    const left = Math.max(0, end - fraction)
    const size = after - start
    const toEnd = pagesLeft == null || size <= 0 ? pagesLeft
        : Math.max(0, Math.round((end - start) * pages / size) - page - 1)
    // Where in the chapter the page is, of those this file holds.
    const begin = Math.max(start, tickFractions.findLast(x => x < fraction - 1e-9) ?? start)
    const before = size > 0 ? Math.round((begin - start) * pages / size) : 0
    return {
        time: { ...d.time, section: fraction < 1 ? total * left / (1 - fraction) : 0 },
        pagesLeft: toEnd,
        ...(toEnd != null && page >= before
            ? { chapterPage: [page - before + 1, page - before + 1 + toEnd] } : {}),
    }
}

const endShown = index => {
    const r = view.renderer
    if (!r.scrolled) return sectionFraction + pageShare > 0.999
    const frame = r.getContents().find(c => c.index === index)?.doc.defaultView?.frameElement
    return !!frame && frame.getBoundingClientRect().bottom
        <= r.shadowRoot.getElementById('container').getBoundingClientRect().bottom + 2
}

export const sendRelocate = (d, reason = 'refresh') => {
    if (reason === 'page' || reason === 'scroll' || reason === 'snap') {
        unmarkPlace()
        typed = null
    }
    const index = d.section?.current ?? sectionOf(d.cfi)
    const r = view.renderer
    const pages = r?.scrolled ? 0 : r?.pages ?? 0
    const page = r?.scrolled ? 0 : r?.page ?? 0
    const sections = view.getSectionFractions()
    const from = sections[index], to = sections[index + 1]
    const start = from == null || to == null ? d.fraction ?? 0 : from + sectionFraction * (to - from)
    const chapter = kind === 'web' ? null : chapterLeft(d, index, pages, page, sections)
    const failed = kind === 'web'
        && !!r.getContents().find(c => c.index === index)?.doc.querySelector('p.mg-error')
    post('relocate', {
        cfi: d.cfi,
        ...shownText(d.range, from == null || to == null ? 0 : pageShare * (to - from)),
        stored: toStored(d.cfi, index, d.range),
        index,
        sectionId: sectionIdOf(index),
        fraction: d.fraction ?? 0,
        start,
        sectionFraction,
        // The part of the section on the screen.
        share: pageShare,
        // A web novel's chapter sizes are unknown, so foliate's counts are made up.
        location: kind === 'web' ? null : locationOf(d.location),
        time: chapter ? chapter.time : webTime(index),
        toc: d.tocItem ? { label: d.tocItem.label?.trim() ?? '', href: d.tocItem.href ?? '' } : null,
        printPage: d.pageItem?.label ?? null,
        pagesLeft: chapter?.pagesLeft ?? (pages ? Math.max(0, pages - page - 1) : null),
        chapterPage: chapter?.chapterPage ?? (pages ? [page + 1, pages] : null),
        atEnd: !!r?.atEnd,
        atStart: !!r?.atStart,
        reason,
        // Read on by itself: the app's bars stay as they are.
        ...(autoScroll.driving ? { auto: true } : {}),
        bookmark: bookmarksHere(d.range, index)[0] ?? null,
        ...(failed ? { failed } : kind === 'web' && endShown(index) ? { sectionEnd: true } : {}),
    })
}

/** Characters of Chinese, Japanese and Korean, else words, on the screen, and
 * the screen's share of the book. */
const shownText = (range, span) => {
    const text = range?.toString() ?? ''
    const marks = text.match(/[\p{sc=Han}\p{sc=Hiragana}\p{sc=Katakana}\p{sc=Hangul}]/gu)?.length ?? 0
    const cjk = marks > text.length / 4
    return {
        span,
        characters: cjk ? marks : 0,
        words: cjk ? 0 : text.match(/[\p{L}\p{N}]+/gu)?.length ?? 0,
    }
}

/** turnNow tells a turn from one the paginator ignored. */
export let relocations = 0

/** Unlike the view's, the renderer's has the reason and the section fraction. */
export const onPageMoved = e => {
    sectionFraction = e.detail.fraction ?? 0
    pageShare = e.detail.size ?? 0
    lastReason = e.detail.reason ?? null
    relocations++
    // A new layout moves the page too, but not away from the voice.
    if (ttsAim && !ttsMoving && lastReason !== 'anchor') setAway(!aimShown())
    // While the text moves by itself a menu stays, which a hand opened.
    if (lastReason === 'anchor') settleMenu()
    else if (!autoScroll.driving) hideMenu()
    const { primaryIndex, page, scrolled } = view.renderer
    const at = `${primaryIndex}:${page}`
    // A swipe too short to turn the page reports it again.
    if (options.pageTurn === 'fade' && !options.reducedMotion && !scrolled && at !== shownPage
        && (lastReason === 'page' || lastReason === 'snap')) {
        bookEl.classList.remove('fade')
        void bookEl.offsetWidth
        bookEl.classList.add('fade')
    }
    shownPage = at
}

export const setTicks = list => { tickFractions = list.map(x => x.f).sort((a, b) => a - b) }
