import { Translations } from './translate.js'
import { post } from './app.js'
import { outerRect } from './dom.js'
import { glossSet } from './gloss.js'
import { applyGuide } from './guide.js'
import { dropSelection } from './menu.js'
import { appCurl, options, useOptions, view } from './state.js'
import { bookStyles, wroteDown } from './styles.js'
import { autoScroll, changed, movedAt, stopPeeking, touching } from './turns.js'
import { setsVertical } from './vertical.js'
import { showVoice, ttsUnit } from './voice.js'

const scrollFade = 14

/** The paginator lays the book out again on every set, even to the same value. */
const setAttribute = (el, name, value) => {
    if (value == null) {
        if (el.hasAttribute(name)) el.removeAttribute(name)
    } else if (el.getAttribute(name) !== value) el.setAttribute(name, value)
}

export const applyLayout = () => {
    const r = view?.renderer
    if (!r) return
    const o = options
    const { top, bottom, left, right } = o.insets
    setAttribute(r, 'flow', o.view === 'scrolled' ? 'scrolled' : 'paginated')
    setAttribute(r, 'gap', `${Math.max(0, o.margin) * 2}%`)
    setAttribute(r, 'margin-top', `${top}px`)
    setAttribute(r, 'margin-bottom', `${bottom}px`)
    setAttribute(r, 'margin-left', `${left}px`)
    setAttribute(r, 'margin-right', `${right}px`)
    // A line length that cuts columns would stack two tiers of them on a phone.
    setAttribute(r, 'max-inline-size',
        o.maxWidth > 0 && !setsVertical() && !(wroteDown && !o.horizontal) ? `${o.maxWidth}px` : '9999px')
    // One column when scrolling, otherwise lines get twice as long.
    setAttribute(r, 'max-column-count', o.view === 'scrolled' || o.spread === 'off' ? '1' : '2')
    setAttribute(r, 'no-continuous-scroll', o.view === 'scrolled' && !o.continuous ? '' : null)
    setAttribute(r, 'scroll-fade', o.view === 'scrolled' ? `${scrollFade}px` : null)
    // With the app's curl the page turns at once and its drags are the app's.
    const own = appCurl()
    const layered = !own && !o.reducedMotion && (o.pageTurn === 'slide' || o.pageTurn === 'curl')
    setAttribute(r, 'animated', layered ? '' : null)
    setAttribute(r, 'turn-style', layered ? o.pageTurn : null)
    setAttribute(r, 'no-swipe', own ? '' : null)
    // Nor held after a turn: the next one may come at once.
    setAttribute(r, 'data-native-paper-commit', own ? '' : null)
}

/** setStyles reflows every loaded section, so an unchanged style is skipped. */
let appliedStyles = null

export const applyStyles = () => {
    const r = view?.renderer
    if (typeof r?.setStyles !== 'function') return
    const styles = bookStyles()
    const key = styles.join('\n')
    if (key === appliedStyles) return
    appliedStyles = key
    r.setStyles(styles)
}

const applyTheme = () => {
    const t = options.theme
    const root = document.documentElement
    root.classList.toggle('dark', !!t.dark)
    root.style.setProperty('--bg', t.bg)
    root.style.setProperty('--fg', t.fg)
    root.style.setProperty('--accent', t.link)
}

export const setOptions = (next = {}) => {
    const { link, dark } = options.theme
    if (next.locked && !options.locked) dropSelection()
    useOptions({
        ...options, ...next,
        theme: { ...options.theme, ...next.theme },
        insets: { ...options.insets, ...next.insets },
        labels: { ...options.labels, ...next.labels },
    })
    stopPeeking()
    applyTheme()
    applyLayout()
    applyGuide()
    applyStyles()
    glossSet()
    // openBook sets the options before the view has its renderer.
    if (link !== options.theme.link && view?.renderer) view.redrawSearch()
    // The read-aloud marks take the theme's colour.
    if (ttsUnit && (link !== options.theme.link || dark !== options.theme.dark)) showVoice(true)
    // openBook sets the options before the view knows the book.
    if (view?.book) translate()
}

/** Pages laid out fixed have no room under a paragraph. */
export const translate = () => translations.set(view.isFixedLayout ? null : options.translate)

/** Scrolled, the first line stays at its height; paged, on the page shown. */
const reflowKeeping = change => {
    const r = view.renderer
    const range = view.lastLocation?.range
    const line = () => {
        const rect = [...range?.getClientRects() ?? []].find(x => x.width && x.height)
        return rect && outerRect(range.startContainer.ownerDocument, rect)
    }
    const shown = rect => rect && rect.right > 0 && rect.left < innerWidth
        && rect.bottom > 0 && rect.top < innerHeight
    const before = line()
    change()
    r.render()
    const after = before && line()
    if (after && r.scrolled) {
        r.containerPosition += r.scrollProp === 'scrollLeft'
            ? after.left - before.left : after.top - before.top
        autoScroll.rebase()
    } else if (after && shown(before) && !shown(after)) {
        // The paginator held on to a share of the chapter, not to these words.
        void r.scrollToAnchor(range)
    }
    changed('page')
}

export const translations = new Translations({
    contents: () => view?.renderer?.getContents() ?? [],
    visible: () => view?.lastLocation?.range ?? null,
    scrolled: () => !!view?.renderer?.scrolled,
    // A new layout would cut off a turn or a fling.
    busy: () => touching() || performance.now() - movedAt < 400
        && !(autoScroll.on && view.renderer.scrolled),
    ask: request => post('translate', request),
    reflow: reflowKeeping,
})

export const resetStyles = () => { appliedStyles = null }
