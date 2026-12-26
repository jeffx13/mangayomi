// The text up to the page being read, for the questions that go to the AI.
import { collapse } from './foliate/epubcfi.js'
import { view } from './state.js'
import { textIndexOf, textOffsetAt } from './text-index.js'

/** Where the page ends. */
export const pageEnd = () => {
    const at = view?.lastLocation
    return at?.cfi ? { index: at.section.current, cfi: collapse(at.cfi, true) } : null
}

/** Each section's text up to the page, with its whole length; [only] the current one. */
export const storyText = async only => {
    const end = pageEnd()
    if (!end) return null
    const sections = []
    for (let i = only ? end.index : 0; i <= end.index; i++) {
        const section = view.book.sections[i]
        // Notes may speak of what comes later.
        if (i < end.index && section.linear === 'no') continue
        const doc = await section.createDocument()
        const found = textIndexOf(doc)
        let upTo = found.text.length
        if (i === end.index) {
            const range = view.resolveCFI(end.cfi).anchor(doc)
            upTo = textOffsetAt(found, range.startContainer, range.startOffset)
        }
        sections.push([i, found.text.slice(0, upTo), found.text.length])
    }
    return { ...end, sections }
}
