import { FootnoteHandler } from './foliate/footnotes.js'
import { post } from './app.js'
import { note } from './dom.js'
import { closeLookup, lookup } from './lookup.js'
import { bindSelection, button } from './menu.js'
import { kind, options, view } from './state.js'
import { bookStyles, markAlignment } from './styles.js'

const footnotes = new FootnoteHandler()

export const onLink = e => {
    if (options.locked) return e.preventDefault()
    const { href } = e.detail
    const from = view.lastLocation
    // Footnote references open the note in a card.
    const handled = footnotes.handle(view.book, e)
    if (handled) {
        const asked = ++noteAsked
        handled.catch(err => {
            if (asked !== noteAsked) return
            // Not a footnote, or it failed to load: follow the link instead.
            console.warn(err)
            closeNote()
            jumpTo(href, from)
        })
        return
    }
    e.preventDefault()
    jumpTo(href, from)
}

const jumpTo = async (href, from) => {
    // A link that goes nowhere leaves the Back chip alone.
    if (!await view.goTo(href, { focus: true })) return
    post('jumped', {
        cfi: from?.cfi ?? null,
        page: from?.pageItem?.label ?? (from?.location && kind !== 'web' ? from.location.current + 1 : null),
    })
}

let noteView = null
let noteAsked = 0
// The note's view loads only once it is in the document.
footnotes.addEventListener('before-render', e => {
    const { view: nv } = e.detail
    closeNote()
    noteView = nv
    nv.addEventListener('load', ({ detail: { doc } }) => {
        markAlignment(doc)
        bindSelection(doc, null)
    })
    nv.addEventListener('link', ev => {
        ev.preventDefault()
        closeNote()
        jumpTo(ev.detail.href, view.lastLocation)
    })
    nv.addEventListener('external-link', ev => {
        ev.preventDefault()
        post('external', { href: ev.detail.href })
    })
    note.querySelector('.body').replaceChildren(nv)
    note.classList.add('loading')
    note.hidden = false
    nv.renderer.setAttribute('flow', 'scrolled')
    // Show only the note, not the sections around it.
    nv.renderer.setAttribute('no-continuous-scroll', '')
    nv.renderer.setAttribute('no-preload', '')
    nv.renderer.setAttribute('margin-top', '12px')
    nv.renderer.setAttribute('margin-bottom', '12px')
    nv.renderer.setAttribute('gap', '8%')
    // A note of its own few lines is read across.
    nv.renderer.setStyles?.(bookStyles({ down: false }))
})

footnotes.addEventListener('render', e => {
    const { view: nv, href } = e.detail
    if (nv !== noteView) return
    const l = options.labels
    note.querySelector('.actions').replaceChildren(
        button(l.goToNote, () => { closeNote(); jumpTo(href, view.lastLocation) }),
        button(l.close, closeNote),
    )
    // Fit the note's height, up to just over half the screen.
    const body = note.querySelector('.body')
    const h = nv.renderer.getContents()[0]?.doc?.documentElement?.getBoundingClientRect().height
    if (h) body.style.height = `${Math.min(Math.ceil(h) + 28, innerHeight * 0.55)}px`
    note.classList.remove('loading')
    // So the app's back gesture closes it first.
    post('footnote', { open: true })
})
note.addEventListener('click', e => { if (e.target === note) closeNote() })
export const inNote = doc => !!doc && !!noteView?.renderer?.getContents?.().some(c => c.doc === doc)

export const closeNote = () => {
    if (note.hidden) return
    if (lookup && inNote(lookup.doc)) closeLookup()
    note.hidden = true
    noteView?.close?.()
    note.querySelector('.body').replaceChildren()
    noteView = null
    post('footnote', { open: false })
}
