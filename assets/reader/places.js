import * as CFI from './foliate/epubcfi.js'
import { Overlayer } from './foliate/overlayer.js'
import { kind, options, view } from './state.js'
import { changed } from './turns.js'
import { linesOf } from './vertical.js'
import { anchorOf } from './voice.js'

/** Web novels store places relative to their chapter. */
export const toFull = (cfi, index) => kind === 'web' && cfi && index != null
    ? CFI.joinIndir(view.getCFI(index), cfi) : cfi

export const toStored = (cfi, index, range) => kind === 'web'
    ? (range ? CFI.fromRange(range) : null) : cfi

export const sectionOf = cfi => {
    try { return view.resolveCFI(cfi).index } catch { return -1 }
}

/** A new edition may move the section in the reading order, which a CFI counts by. */
export const inSection = (cfi, id) => {
    const index = kind === 'web' || !id ? -1 : sectionIndex(id)
    const rest = /^epubcfi\([^!]*!(.*)\)$/.exec(cfi ?? '')?.[1]
    return !rest || !view.book.sections[index] || sectionOf(cfi) === index
        ? cfi : CFI.joinIndir(view.getCFI(index), rest)
}

/** A spot, else the words read aloud there, else the fraction once stored. */
export const placeOf = async position => {
    if (position?.cfi)
        return view.resolveNavigation(toFull(inSection(position.cfi, position.section), position.index))
    const index = position?.section == null ? -1 : sectionIndex(position.section)
    if (index < 0) return null
    const f = Math.min(Math.max(position.fraction ?? 0, 0), 1)
    const place = { index, anchor: () => f }
    if (position.after) {
        const there = anchorOf([index, position.after, position.start ?? 0, position.before ?? ''])
        // Asked of the whole section first: the page may hold a chunk.
        if (there(await view.book.sections[index].createDocument())) place.anchor = there
    }
    return place
}

// The place in a web chapter that could not be fetched, for when it is.
let unplaced = null

export const goToPlace = place => view.renderer.goTo({
    index: place.index,
    anchor: doc => {
        if (!doc.querySelector('p.mg-error')) return place.anchor?.(doc)
        unplaced = place
        return 0
    },
})

// The words gone to, marked until the page is turned or tapped.
const PLACE_MARK = 'mg-place'

let placeMark = null

export const markPlace = position => {
    const full = toFull(inSection(position.cfi, position.section), position.index)
    const { index, anchor } = view.resolveNavigation(full)
    const content = view.renderer.getContents().find(c => c.index === index)
    const range = content && anchor(content.doc)
    if (!range?.startContainer) return
    content.overlayer?.add(PLACE_MARK, range, Overlayer.highlight,
        { ...linesOf(content.doc), color: options.theme.link })
    placeMark = content.overlayer
    changed('shown')
}

export const unmarkPlace = () => {
    if (!placeMark) return
    placeMark.remove(PLACE_MARK)
    placeMark = null
    changed('shown')
}

/** The spine idref for an EPUB. */
export const sectionIdOf = index => {
    const href = view.book.sections[index]?.id
    return view.book.resources?.getItemByHref?.(href)?.id ?? href ?? `${index}`
}

const sectionIndex = id => {
    const sections = view.book.sections
    let i = sections.findIndex(s => s.id === id)
    if (i < 0) {
        const href = view.book.resources?.getItemByID?.(id)?.href
        if (href) i = sections.findIndex(s => s.id === href)
    }
    if (i < 0 && /^\d+$/.test(String(id))) i = Number(id)
    return i
}

export const resetPlaces = () => {
    unplaced = null
    placeMark = null
}

export const takeUnplaced = () => {
    const place = unplaced
    unplaced = null
    return place
}
