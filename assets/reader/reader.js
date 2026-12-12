// The book reader's page: foliate-js's <foliate-view> and what follows the
// text (the selection and highlight menus, the footnote card, the line
// guide). It talks to the app through flutter_inappwebview's
// `callHandler('reader', message)`; the app calls `window.reader.*` back.
// Opened in a plain browser (dev/reader_serve.py) it logs its messages to the
// console and `window.__messages`, and opens `?book=`.
import './foliate/view.js'
import { Overlayer } from './foliate/overlayer.js'
import { FootnoteHandler } from './foliate/footnotes.js'
import * as CFI from './foliate/epubcfi.js'

const params = new URLSearchParams(location.search)
const inApp = params.has('app')
const platformReady = inApp
    ? new Promise(resolve => {
        if (globalThis.flutter_inappwebview?.callHandler) resolve()
        else addEventListener('flutterInAppWebViewPlatformReady', resolve, { once: true })
    })
    : Promise.resolve()
globalThis.__messages = []

/** Sends [type] to the app; resolves with its answer. */
const post = async (type, data = {}) => {
    const message = { type, ...data }
    if (!inApp) {
        globalThis.__messages.push(message)
        if (type !== 'relocate') console.log('[reader]', type, data)
        return globalThis.__answer?.(message) ?? null
    }
    await platformReady
    return globalThis.flutter_inappwebview.callHandler('reader', message)
}

const report = (where, e) => post('error', {
    message: `${where}: ${e?.message ?? e}`,
    stack: String(e?.stack ?? '').slice(0, 1500),
})
addEventListener('error', e => {
    // a layout that settles over two frames, not a fault
    if (/ResizeObserver loop/.test(e.message)) return
    report('error', e.error ?? e.message)
})
addEventListener('unhandledrejection', e => report('promise', e.reason))

const $ = s => document.querySelector(s)
const bookEl = $('#book')
const menu = $('#menu')
const note = $('#note')
const guide = $('#guide')
const fontsBase = new URL('fonts/', import.meta.url).href

// ---------------------------------------------------------------------------
// Options
// ---------------------------------------------------------------------------

const defaults = {
    theme: { bg: '#ffffff', fg: '#1c1c1e', link: '#1a64c8', dark: false },
    font: 'original', // or a CSS font-family list
    fontSize: 100, // percent of the book's size
    lineHeight: 0, // 0: the book's
    margin: 6, // percent, each side
    maxWidth: 680, // px of one column of text; 0: none
    justify: true,
    hyphenate: true,
    letterSpacing: 0, // em
    wordSpacing: 0, // em
    paragraphs: 'book', // book | indent | spaced
    bold: false,
    publisherStyles: true,
    view: 'paged', // paged | scrolled
    continuous: true, // scrolled: straight across chapter ends
    pageTurn: 'slide', // slide | fade | none
    taps: 'margins', // margins | forward | none
    spread: 'auto', // auto | off
    horizontal: false, // vertical books laid out horizontally
    lineGuide: false,
    insets: { top: 44, bottom: 40, left: 0, right: 0 },
    labels: {
        copy: 'Copy', define: 'Define', translate: 'Translate',
        highlight: 'Highlight', note: 'Note', delete: 'Delete',
        goToNote: 'Go to note', close: 'Close',
    },
}
let options = structuredClone(defaults)

const colors = {
    yellow: '#ffd60a', green: '#30d158', blue: '#64b5ff',
    pink: '#ff6fae', purple: '#bf8cff',
}

const fontFaces = () => {
    const latin = 'U+0000-00FF, U+0131, U+0152-0153, U+02BB-02BC, U+02C6, U+02DA, U+02DC, U+0304, U+0308, U+0329, U+2000-206F, U+20AC, U+2122, U+2191, U+2193, U+2212, U+2215, U+FEFF, U+FFFD'
    const ext = 'U+0100-02BA, U+02BD-02C5, U+02C7-02CC, U+02CE-02D7, U+02DD-02FF, U+0304, U+0308, U+0329, U+1D00-1DBF, U+1E00-1E9F, U+1EF2-1EFF, U+2020, U+20A0-20AB, U+20AD-20C0, U+2113, U+2C60-2C7F, U+A720-A7FF'
    const face = (family, file, weight, style, range) => `@font-face {
        font-family: "${family}"; font-style: ${style}; font-weight: ${weight};
        font-display: swap; src: url("${fontsBase}${file}") format("woff2");
        unicode-range: ${range}; }`
    const faces = []
    for (const [sub, range] of [['latin', latin], ['latin-ext', ext]]) {
        for (const style of ['normal', 'italic'])
            faces.push(face('Literata', `literata-${sub}-wght-${style}.woff2`, '200 900', style, range))
        faces.push(face('Lexend', `lexend-${sub}-wght-normal.woff2`, '100 900', 'normal', range))
        for (const weight of [400, 700]) for (const style of ['normal', 'italic'])
            faces.push(face('Atkinson Hyperlegible',
                `atkinson-hyperlegible-${sub}-${weight}-${style}.woff2`, weight, style, range))
    }
    faces.push(`@font-face { font-family: "OpenDyslexic"; font-weight: 400;
        src: url("${new URL('fonts/OpenDyslexic-Regular.otf', import.meta.url)}"); }`)
    faces.push(`@font-face { font-family: "OpenDyslexic"; font-weight: 700;
        src: url("${new URL('fonts/OpenDyslexic-Bold.otf', import.meta.url)}"); }`)
    return faces.join('\n')
}

const isCJK = lang => /^(zh|ja|ko)\b/i.test(lang ?? '')

/** The CSS on top of a section: [before the book's, after it]. */
const bookStyles = () => {
    const o = options
    const web = kind === 'web'
    const own = web || !o.publisherStyles
    const t = o.theme
    const text = ':where(p, li, dd, dt, blockquote, td, th, figcaption, div, span)'
    const block = ':where(p, li, dd, blockquote)'
    const lang = view?.language?.canonical ?? ''
    const before = `
        ${fontFaces()}
        html { color: ${t.fg}; background: ${t.bg}; }
        ${own ? `html { font-family: Georgia, "Iowan Old Style", "Times New Roman", serif;
            line-height: 1.55; }` : ''}
        ${web ? `img, video { max-width: 100%; height: auto; } table { border-collapse: collapse; }
            td, th { border: 1px solid color-mix(in srgb, currentColor 25%, transparent); padding: .3em .5em; }` : ''}`
    const after = `/* mangayomi */
        html {
            color-scheme: ${t.dark ? 'dark' : 'light'};
            color: ${t.fg} !important;
            background: ${t.bg} !important;
            font-size: ${o.fontSize}% !important;
            -webkit-text-size-adjust: none;
            text-size-adjust: none;
            --overlayer-highlight-opacity: ${t.dark ? 0.38 : 0.32};
            --overlayer-highlight-blend-mode: ${t.dark ? 'screen' : 'multiply'};
            ${o.horizontal ? 'writing-mode: horizontal-tb !important;' : ''}
        }
        body { color: inherit !important; background: transparent !important;
            -webkit-touch-callout: none; }
        body ${text} { color: inherit !important; }
        a:any-link, a:any-link * { color: ${t.link} !important; }
        ${t.dark ? `body :where(div, p, span, section, article, aside, table, tr, td, th,
            blockquote, pre, code, ul, ol, li, dl, dd, dt, header, footer, figure, figcaption)
            { background-color: transparent !important; border-color: color-mix(in srgb,
            currentColor 25%, transparent) !important; }
            hr { border-color: color-mix(in srgb, currentColor 30%, transparent) !important; }
            /* line art drawn for white paper would vanish on a dark page */
            body img { background-color: #f2f2f2; }`
            : ''}
        ${o.horizontal ? 'body, body * { writing-mode: horizontal-tb !important; }' : ''}
        ${o.font !== 'original' ? `html, body, body :not(code, pre, kbd, samp, code *, pre *)
            { font-family: ${o.font} !important; }` : ''}
        ${o.lineHeight > 0 ? `body ${text} { line-height: ${o.lineHeight} !important; }` : ''}
        ${o.letterSpacing ? `body { letter-spacing: ${o.letterSpacing}em !important; }` : ''}
        ${o.wordSpacing ? `body { word-spacing: ${o.wordSpacing}em !important; }` : ''}
        ${o.bold ? `body ${text} { font-weight: 600 !important; }
            body :where(b, strong, h1, h2, h3, h4, h5, h6) { font-weight: 800 !important; }` : ''}
        body ${block}:not([data-mg-align]) {
            text-align: ${o.justify ? 'justify' : 'start'} !important;
            hyphens: ${o.hyphenate && !isCJK(lang) ? 'auto' : 'manual'} !important;
            -webkit-hyphens: ${o.hyphenate && !isCJK(lang) ? 'auto' : 'manual'} !important;
        }
        body [data-mg-align="center"] { text-align: center !important; }
        body [data-mg-align="right"] { text-align: right !important; }
        body [data-mg-align="end"] { text-align: end !important; }
        ${o.paragraphs === 'indent' ? `body p { text-indent: 1.4em !important;
            margin-top: 0 !important; margin-bottom: 0 !important; }
            body :is(h1, h2, h3, h4, h5, h6, hr, blockquote, figure, div:not(:has(p))) + p,
            body p:first-child { text-indent: 0 !important; }` : ''}
        ${o.paragraphs === 'spaced' ? `body p { text-indent: 0 !important;
            margin-top: 0 !important; margin-bottom: .9em !important; }` : ''}
        img, svg, video { max-width: 100%; }
        ::selection { background: color-mix(in srgb, ${'#0a84ff'} 35%, transparent); }`
    return [before, after]
}

/** Marks a section's lines centred or right-aligned by the book, before our
 * justify or start applies, so they stay as the book has them. */
const markAlignment = doc => {
    const ours = [...doc.querySelectorAll('style')]
        .filter(s => s.textContent.startsWith('/* mangayomi */'))
    for (const s of ours) s.media = 'not all'
    try {
        for (const el of doc.body?.querySelectorAll('p, li, dd, blockquote, div') ?? []) {
            const align = doc.defaultView.getComputedStyle(el).textAlign
            if (align === 'center' || align === 'right' || align === 'end'
                || (align === '-webkit-center'))
                el.setAttribute('data-mg-align', align === '-webkit-center' ? 'center' : align)
        }
    } finally {
        for (const s of ours) s.media = ''
    }
}

const applyLayout = () => {
    const r = view?.renderer
    if (!r) return
    const o = options
    const { top, bottom, left, right } = o.insets
    r.setAttribute('flow', o.view === 'scrolled' ? 'scrolled' : 'paginated')
    r.setAttribute('gap', `${Math.max(0, o.margin) * 2}%`)
    r.setAttribute('margin-top', `${top}px`)
    r.setAttribute('margin-bottom', `${bottom}px`)
    r.setAttribute('margin-left', `${left}px`)
    r.setAttribute('margin-right', `${right}px`)
    r.setAttribute('max-inline-size', o.maxWidth > 0 ? `${o.maxWidth}px` : '9999px')
    // one column when scrolled, or the line runs twice as long
    r.setAttribute('max-column-count', o.view === 'scrolled' || o.spread === 'off' ? '1' : '2')
    if (o.view === 'scrolled' && !o.continuous) r.setAttribute('no-continuous-scroll', '')
    else r.removeAttribute('no-continuous-scroll')
    if (o.pageTurn === 'slide') {
        r.setAttribute('animated', '')
        r.setAttribute('turn-style', 'slide')
    } else {
        r.removeAttribute('animated')
        r.removeAttribute('turn-style')
    }
}

const applyTheme = () => {
    const t = options.theme
    const root = document.documentElement
    root.classList.toggle('dark', !!t.dark)
    root.style.setProperty('--bg', t.bg)
    root.style.setProperty('--fg', t.fg)
    root.style.setProperty('--accent', t.link)
}

const applyGuide = () => {
    guide.hidden = !options.lineGuide
    const px = 16 * options.fontSize / 100 * (options.lineHeight || 1.55)
    guide.style.setProperty('--h', `${Math.round(px * 2.1)}px`)
}

const setOptions = (next = {}) => {
    options = {
        ...options, ...next,
        theme: { ...options.theme, ...next.theme },
        insets: { ...options.insets, ...next.insets },
        labels: { ...options.labels, ...next.labels },
    }
    applyTheme()
    applyLayout()
    applyGuide()
    if (view?.renderer) view.renderer.setStyles(bookStyles())
}

// ---------------------------------------------------------------------------
// The book
// ---------------------------------------------------------------------------

let view
let kind = 'book' // or 'web'
let webSections = []
const footnotes = new FootnoteHandler()
const annotations = new Map() // full CFI -> annotation
let lastColor = 'yellow'
let lastUnderline = false
let lastTapOnAnnotation = 0
let selectionCleared = 0
let lastJumpPage = null

/** A web novel as a foliate book: each chapter a section, its HTML asked of
 * the app as it comes into view (and the next ones ahead). */
const makeWebBook = ({ sections, title, language }) => {
    const cache = new Map()
    const html = index => {
        if (!cache.has(index)) {
            const p = post('section', { index }).then(page => {
                if (typeof page !== 'string') throw new Error('no text')
                return page
            }).catch(e => {
                cache.delete(index)
                return `<!DOCTYPE html><html><body><p class="mg-error">${
                    String(e?.message ?? e).replace(/[<&]/g, '')}</p>
                    <p><a href="#mg-retry-${index}">Retry</a></p></body></html>`
            })
            cache.set(index, p)
        }
        return cache.get(index)
    }
    const urls = new Map()
    return {
        metadata: { title, language },
        dir: 'ltr',
        toc: sections.map((s, i) => ({ label: s.title, href: `${i}` })),
        sections: sections.map((s, i) => ({
            id: `${i}`,
            linear: 'yes',
            size: 3000,
            load: async () => {
                const url = URL.createObjectURL(new Blob([await html(i)], { type: 'text/html' }))
                urls.set(i, url)
                return url
            },
            unload: () => {
                const url = urls.get(i)
                if (url) URL.revokeObjectURL(url)
                urls.delete(i)
            },
            createDocument: async () =>
                new DOMParser().parseFromString(await html(i), 'text/html'),
        })),
        resolveHref: href => {
            const [i, frag] = String(href).split('#')
            const index = Number(i)
            if (!Number.isInteger(index)) return null
            return { index, anchor: frag ? doc => doc.getElementById(frag) : () => 0 }
        },
        splitTOCHref: href => String(href).split('#'),
        getTOCFragment: (doc, id) => doc.getElementById(id),
        isExternal: href => /^[a-z][\w+.-]*:/i.test(href),
        retry: index => cache.delete(index),
    }
}

/** Web novels keep places relative to their chapter: these turn one into
 * the book's whole CFI and back. */
const toFull = (cfi, index) => kind === 'web' && cfi && index != null
    ? CFI.joinIndir(view.getCFI(index), cfi) : cfi
const toStored = (cfi, index, range) => kind === 'web'
    ? (range ? CFI.fromRange(range) : null) : cfi

const sectionOf = cfi => {
    try { return view.resolveCFI(cfi).index } catch { return -1 }
}

const tocOf = items => (items ?? []).map(({ label, href, subitems }) => ({
    label: (label ?? '').trim(), href: href ?? '',
    ...(subitems?.length ? { subitems: tocOf(subitems) } : {}),
}))

/** Print page labels by section start, for the contents. */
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

const open = async ({ url, sections, title, language, position, textStart,
    annotations: list, options: next } = {}) => {
    kind = sections ? 'web' : 'book'
    webSections = sections ?? []
    if (view) { view.close(); view.remove() }
    view = document.createElement('foliate-view')
    bookEl.replaceChildren(view)
    view.addEventListener('relocate', onRelocate)
    view.addEventListener('load', onLoad)
    view.addEventListener('link', onLink)
    view.addEventListener('external-link', e => {
        e.preventDefault()
        post('external', { href: e.detail.href })
    })
    view.addEventListener('draw-annotation', onDrawAnnotation)
    view.addEventListener('show-annotation', onShowAnnotation)
    setOptions(next)
    try {
        await view.open(kind === 'web'
            ? makeWebBook({ sections, title, language }) : url)
    } catch (e) {
        post('failed', { message: String(e?.message ?? e), name: e?.name ?? '' })
        return
    }
    // the view's relocate leaves out why it moved and the section's share
    view.renderer.addEventListener('relocate', e => {
        sectionFraction = e.detail.fraction ?? 0
        lastReason = e.detail.reason ?? null
    })
    applyLayout()
    view.renderer.setStyles(bookStyles())

    // An exact place; else a section and the share of it read (as versions
    // before 0.9.108 kept it); else the book's text start, or its beginning.
    let lastLocation = null
    let placed = false
    if (position?.cfi) lastLocation = toFull(position.cfi, position.index)
    else if (position?.section != null) {
        const index = sectionIndex(position.section)
        if (index >= 0) {
            const f = Math.min(Math.max(position.fraction ?? 0, 0), 1)
            await view.renderer.goTo({ index, anchor: () => f })
            view.history.pushState(view.lastLocation?.cfi ?? index)
            placed = true
        }
    }
    if (!placed) await view.init({ lastLocation, showTextStart: !!textStart })
    for (const a of list ?? []) addAnnotation(a)

    const { book } = view
    const fractions = view.getSectionFractions()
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
    const ticks = []
    const tick = (items, depth) => {
        for (const item of items ?? []) {
            try {
                const index = book.resolveHref?.(item.href)?.index
                if (index != null && fractions[index] != null)
                    ticks.push({ f: fractions[index], label: item.label?.trim() ?? '', depth })
            } catch {}
            if (depth < 1) tick(item.subitems, depth + 1)
        }
    }
    tick(book.toc, 0)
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
        dir: book.dir ?? 'ltr',
        fixedLayout: view.isFixedLayout,
        lastPage: pageList.at(-1)?.label ?? null,
        sectionIds: book.sections.map((_, i) => sectionIdOf(i)),
        sectionHrefs: book.sections.map(s => s?.id ?? ''),
        linear: book.sections.map(s => s?.linear !== 'no'),
    })
}

/** The id the app's rows know [index] by: the spine's idref for an EPUB. */
const sectionIdOf = index => {
    const href = view.book.sections[index]?.id
    return view.book.resources?.getItemByHref?.(href)?.id ?? href ?? `${index}`
}

/** A section by its id: the path foliate knows it by, or its manifest id. */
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

/** The app's copy of the book's cover and details, for a book it cannot
 * read itself (Kindle, FB2). */
const details = async () => {
    const blob = await view.book.getCover?.()
    let cover = null
    if (blob) cover = await toBase64(blob)
    return { cover }
}

const toBase64 = blob => new Promise((resolve, reject) => {
    const r = new FileReader()
    r.onload = () => resolve(String(r.result).split(',')[1] ?? '')
    r.onerror = () => reject(r.error)
    r.readAsDataURL(blob)
})

// ---------------------------------------------------------------------------
// Where the reader is
// ---------------------------------------------------------------------------

let sectionFraction = 0
let lastReason = null

const onRelocate = e => {
    const d = e.detail
    hideMenu()
    if (options.pageTurn === 'fade' && d.reason === 'page') {
        bookEl.classList.remove('fade')
        void bookEl.offsetWidth
        bookEl.classList.add('fade')
    }
    // the renderer's own relocate, with this section's share, comes after
    queueMicrotask(() => sendRelocate(d))
}

const sendRelocate = d => {
    const index = d.section?.current ?? sectionOf(d.cfi)
    const r = view.renderer
    const pages = r?.scrolled ? 0 : r?.pages ?? 0
    const page = r?.scrolled ? 0 : r?.page ?? 0
    post('relocate', {
        cfi: d.cfi,
        stored: toStored(d.cfi, index, d.range),
        index,
        sectionId: sectionIdOf(index),
        fraction: d.fraction ?? 0,
        sectionFraction,
        location: d.location ?? null,
        time: d.time ?? null,
        toc: d.tocItem ? { label: d.tocItem.label?.trim() ?? '', href: d.tocItem.href ?? '' } : null,
        printPage: d.pageItem?.label ?? null,
        pagesLeft: pages ? Math.max(0, pages - page - 1) : null,
        atEnd: !!r?.atEnd,
        atStart: !!r?.atStart,
        reason: lastReason,
        bookmark: bookmarkHere(d.range, index),
    })
}

const bookmarkHere = (range, index) => {
    if (!range) return null
    for (const a of annotations.values()) {
        if (a.kind !== 'bookmark') continue
        try {
            const { index: i, anchor } = view.resolveCFI(toFull(a.cfi, a.index))
            if (i !== index) continue
            const point = anchor(range.startContainer.ownerDocument)
            const at = point?.startContainer ? point : null
            if (!at) continue
            if (range.compareBoundaryPoints(Range.START_TO_START, at) <= 0
                && range.compareBoundaryPoints(Range.END_TO_START, at) >= 0) return a.id
        } catch {}
    }
    return null
}

// ---------------------------------------------------------------------------
// A section as it loads: taps, keys, the selection
// ---------------------------------------------------------------------------

const onLoad = ({ detail: { doc, index } }) => {
    markAlignment(doc)
    doc.addEventListener('click', e => setTimeout(() => onTap(e, doc), 0))
    doc.addEventListener('keydown', onKey)
    doc.addEventListener('selectionchange', () => onSelection(doc, index))
    doc.addEventListener('contextmenu', e => e.preventDefault())
    bindRetry(doc, index)
}

const bindRetry = (doc, index) => {
    for (const a of doc.querySelectorAll('a[href^="#mg-retry-"]')) {
        a.addEventListener('click', e => {
            e.preventDefault()
            e.stopImmediatePropagation()
            refill(doc, index)
        }, true)
    }
}

/** A web chapter that failed is asked for again and put into its page in
 * place: foliate keeps a section it has loaded, so going to it again would
 * show the same error. */
const refill = async (doc, index) => {
    view.book.retry?.(index)
    const page = await view.book.sections[index].createDocument()
    doc.head.append(...[...page.head.querySelectorAll('style')].map(n => doc.importNode(n, true)))
    doc.body.replaceChildren(...[...page.body.childNodes].map(n => doc.importNode(n, true)))
    markAlignment(doc)
    bindRetry(doc, index)
}

const frameOf = doc => doc.defaultView?.frameElement

/** [rect] of something in [doc], in this page's coordinates. */
const outerRect = (doc, rect) => {
    const frame = frameOf(doc)?.getBoundingClientRect() ?? { left: 0, top: 0 }
    return {
        left: frame.left + rect.left, right: frame.left + rect.right,
        top: frame.top + rect.top, bottom: frame.top + rect.bottom,
    }
}

const onTap = (e, doc) => {
    if (e.defaultPrevented) return
    if (e.target?.closest?.('a[href]')) return
    if (performance.now() - lastTapOnAnnotation < 400) return
    if (lookup) {
        // a second click picking another word comes within this
        lookupEnding(400)
        return
    }
    if (!menu.hidden || performance.now() - selectionCleared < 350) {
        hideMenu()
        return
    }
    const sel = doc.getSelection()
    if (sel && !sel.isCollapsed) return
    const frame = frameOf(doc)?.getBoundingClientRect() ?? { left: 0, top: 0 }
    const x = frame.left + e.clientX
    const width = innerWidth
    const img = e.target?.closest?.('img, image')
    if (img) {
        const r = img.getBoundingClientRect()
        const large = r.width * r.height > innerWidth * innerHeight * 0.6
        if (!large || (x > width * 0.3 && x < width * 0.7)) {
            zoomImage(img)
            return
        }
    }
    const zone = x < width * 0.3 ? 'left' : x > width * 0.7 ? 'right' : 'middle'
    if (options.taps === 'none' || zone === 'middle') {
        post('chrome')
        return
    }
    if (options.taps === 'forward') return next()
    return zone === 'left' ? goLeft() : goRight()
}

const atEndThen = async go => {
    if (view.renderer.atEnd) {
        post('end')
        return
    }
    await go()
}
const next = () => atEndThen(() => view.next())
const prev = () => view.prev()
const goLeft = () => view.book.dir === 'rtl' ? next() : prev()
const goRight = () => view.book.dir === 'rtl' ? prev() : next()

const onKey = e => {
    if (e.defaultPrevented || e.altKey) return
    const mod = e.ctrlKey || e.metaKey
    const scrolled = options.view === 'scrolled'
    if (mod && e.key === 'f') { e.preventDefault(); post('search'); return }
    if (mod) return
    switch (e.key) {
        case 'ArrowLeft': e.preventDefault(); goLeft(); break
        case 'ArrowRight': e.preventDefault(); goRight(); break
        case 'ArrowUp': if (!scrolled) { e.preventDefault(); prev() } break
        case 'ArrowDown': if (!scrolled) { e.preventDefault(); next() } break
        case 'PageUp': e.preventDefault(); prev(); break
        case 'PageDown': e.preventDefault(); next(); break
        case ' ': e.preventDefault(); e.shiftKey ? prev() : next(); break
        case 'Escape': hideMenu(); closeNote(); post('escape'); break
    }
}
addEventListener('keydown', onKey)

const zoomImage = async img => {
    try {
        const src = img.currentSrc || img.src || img.getAttribute?.('href')
            || img.getAttributeNS?.('http://www.w3.org/1999/xlink', 'href')
        if (!src) return
        const blob = await (await fetch(src)).blob()
        post('image', { data: await toBase64(blob), type: blob.type })
    } catch (e) {
        report('image', e)
    }
}

// ---------------------------------------------------------------------------
// The menu by a selection: Copy, Define, Translate, Highlight, Note
// ---------------------------------------------------------------------------

let selectionTimer
let menuFor = null // { doc, index, range } or { annotation }
// While the app's lookup card is open: { doc, text }. The looked-up words
// stay selected, a new selection goes to the card instead of the menu, and
// a tap on the page closes the card.
let lookup = null
let lookupTimer
let lookupDeadline = Infinity

const onSelection = (doc, index) => {
    clearTimeout(selectionTimer)
    // a word being picked keeps the card, before it settles
    if (lookup && !doc.getSelection()?.isCollapsed) keepLookup()
    selectionTimer = setTimeout(() => {
        const sel = doc.getSelection()
        if (!sel || sel.isCollapsed || sel.rangeCount === 0 || !sel.toString().trim()) {
            if (menuFor?.doc === doc) {
                hideMenu()
                selectionCleared = performance.now()
            }
            // a tap that clears the selection may send no click; picking
            // another word clears it too, and selects that in time
            if (lookup?.doc === doc) lookupEnding(1200)
            return
        }
        const range = sel.getRangeAt(0)
        if (lookup) lookUp('lookup', doc, index, range)
        else showSelectionMenu(doc, index, range)
    }, lookup ? 400 : 140)
}

/** Sends [range] to the app's lookup card as [type], keeping it selected. */
const lookUp = (type, doc, index, range) => {
    keepLookup()
    hideMenu()
    const text = selectionText(range)
    if (type === 'lookup' && lookup?.doc === doc && lookup.text === text) return
    lookup = { doc, text }
    const rects = [...range.getClientRects()].filter(r => r.width || r.height)
    const middle = rects.length
        ? (outerRect(doc, rects[0]).top + outerRect(doc, rects.at(-1)).bottom) / 2
        : innerHeight / 2
    post(type, {
        text,
        lang: doc.documentElement.lang || view.language?.canonical || '',
        context: sentenceOf(range),
        // the card goes to the other half of the screen
        lower: middle > innerHeight / 2,
        // where a saved word was met, as highlights keep it
        index, cfi: toStored(view.getCFI(index, range), index, range),
    })
}

/** Closes the card in [ms] unless a new selection comes first; never later
 * than a close already on its way. */
const lookupEnding = ms => {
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

const keepLookup = () => {
    clearTimeout(lookupTimer)
    lookupDeadline = Infinity
}

const endLookup = () => {
    keepLookup()
    const doc = lookup?.doc
    lookup = null
    doc?.getSelection()?.removeAllRanges()
    selectionCleared = performance.now()
}

const button = (label, action, cls) => {
    const b = document.createElement('button')
    b.type = 'button'
    b.textContent = label
    if (cls) b.className = cls
    // keeps the book's selection: no focus moves to the menu
    b.addEventListener('pointerdown', e => e.preventDefault())
    b.addEventListener('mousedown', e => e.preventDefault())
    b.addEventListener('click', e => { e.preventDefault(); action() })
    return b
}

const place = rects => {
    menu.hidden = false
    const m = menu.getBoundingClientRect()
    const first = rects[0], last = rects.at(-1)
    const top = options.insets.top + 4
    const bottom = innerHeight - options.insets.bottom - 4
    let y = first.top - m.height - 10
    if (y < top) y = last.bottom + 10
    if (y + m.height > bottom) y = Math.max(top, (first.top + last.bottom - m.height) / 2)
    const cx = (Math.min(first.left, last.left) + Math.max(first.right, last.right)) / 2
    const x = Math.min(Math.max(8, cx - m.width / 2), innerWidth - m.width - 8)
    menu.style.left = `${Math.round(x)}px`
    menu.style.top = `${Math.round(y)}px`
}

const selectionText = range => range.toString().replace(/\s+/g, ' ').trim()

/** The sentence around [range], for the dictionary card. */
const sentenceOf = range => {
    const block = range.startContainer.parentElement?.closest('p, li, dd, blockquote, h1, h2, h3, h4, h5, h6, div')
    const text = (block?.textContent ?? '').replace(/\s+/g, ' ')
    const word = selectionText(range)
    const at = text.indexOf(word)
    if (at < 0) return word
    const start = Math.max(text.lastIndexOf('.', at), text.lastIndexOf('。', at),
        text.lastIndexOf('!', at), text.lastIndexOf('?', at)) + 1
    const ends = ['.', '。', '!', '?'].map(c => text.indexOf(c, at + word.length)).filter(i => i >= 0)
    const end = ends.length ? Math.min(...ends) + 1 : text.length
    return text.slice(start, end).trim().slice(0, 400)
}

const showSelectionMenu = (doc, index, range) => {
    const l = options.labels
    const text = selectionText(range)
    menuFor = { doc, index, range }
    menu.replaceChildren(
        button(l.copy, () => { post('copy', { text }); clearSelection(doc) }),
        button(l.define, () => lookUp('define', doc, index, range)),
        button(l.translate, () => lookUp('translate', doc, index, range)),
        button(l.highlight, () => {
            const a = highlight(doc, index, range)
            clearSelection(doc)
            if (a) showAnnotationMenu(a)
        }),
        button(l.note, () => {
            const a = highlight(doc, index, range)
            clearSelection(doc)
            if (a) post('note', { annotation: a })
        }),
    )
    const rects = [...range.getClientRects()]
        .filter(r => r.width || r.height).map(r => outerRect(doc, r))
    if (rects.length) place([rects[0], rects.at(-1)])
}

const clearSelection = doc => {
    doc.getSelection()?.removeAllRanges()
    hideMenu()
    selectionCleared = performance.now()
}

const hideMenu = () => {
    menu.hidden = true
    menuFor = null
}

// ---------------------------------------------------------------------------
// Highlights, notes and place bookmarks
// ---------------------------------------------------------------------------

const newId = () => Array.from(crypto.getRandomValues(new Uint8Array(12)),
    b => (b % 36).toString(36)).join('')

const highlight = (doc, index, range) => {
    const cfi = view.getCFI(index, range)
    const now = Date.now()
    const a = {
        id: newId(), kind: 'highlight', cfi: toStored(cfi, index, range), index,
        sectionId: sectionIdOf(index),
        text: selectionText(range).slice(0, 1000),
        color: lastColor, underline: lastUnderline, note: '',
        created: now, updated: now,
    }
    addAnnotation(a)
    post('annotation', { op: 'add', annotation: a })
    return a
}

const addAnnotation = a => {
    if (a.deleted) return
    const full = toFull(a.cfi, a.index)
    if (!full) return
    for (const [key, old] of annotations) if (old.id === a.id) {
        annotations.delete(key)
        if (old.kind === 'highlight') view.deleteAnnotation({ value: key })
    }
    annotations.set(full, a)
    if (a.kind === 'highlight') view.addAnnotation({ value: full })
}

const removeAnnotation = id => {
    for (const [key, a] of annotations) if (a.id === id) {
        annotations.delete(key)
        if (a.kind === 'highlight') view.deleteAnnotation({ value: key })
    }
}

const onDrawAnnotation = e => {
    const { draw, annotation } = e.detail
    const a = annotations.get(annotation.value)
    if (!a) return
    const color = colors[a.color] ?? colors.yellow
    if (a.underline) draw(Overlayer.underline, { color, width: 3, padding: 2 })
    else draw(Overlayer.highlight, { color })
}

const onShowAnnotation = e => {
    const a = annotations.get(e.detail.value)
    if (!a) return
    lastTapOnAnnotation = performance.now()
    showAnnotationMenu(a, e.detail)
}

const showAnnotationMenu = (a, { range } = {}) => {
    const l = options.labels
    const update = change => {
        Object.assign(a, change, { updated: Date.now() })
        if (change.color) lastColor = change.color
        if ('underline' in change) lastUnderline = change.underline
        addAnnotation(a)
        post('annotation', { op: 'update', annotation: a })
        showAnnotationMenu(a)
    }
    menuFor = { annotation: a }
    menu.replaceChildren(
        ...Object.keys(colors).map(name => {
            const b = button('', () => update({ color: name, underline: false }),
                `swatch${a.color === name && !a.underline ? ' on' : ''}`)
            b.style.setProperty('--c', colors[name])
            b.setAttribute('aria-label', name)
            return b
        }),
        button('U', () => update({ underline: !a.underline }), `underline${a.underline ? ' on' : ''}`),
        button(l.note, () => { hideMenu(); post('note', { annotation: a }) }),
        button(l.copy, () => { hideMenu(); post('copy', { text: a.text }) }),
        button(l.delete, () => {
            hideMenu()
            removeAnnotation(a.id)
            post('annotation', { op: 'delete', annotation: { ...a, deleted: true, updated: Date.now() } })
        }),
    )
    let rects
    try {
        const r = range ?? (() => {
            const { index, anchor } = view.resolveCFI(toFull(a.cfi, a.index))
            const doc = view.renderer.getContents().find(c => c.index === index)?.doc
            return doc ? anchor(doc) : null
        })()
        const doc = r?.startContainer?.ownerDocument
        if (doc) rects = [...r.getClientRects()].filter(x => x.width).map(x => outerRect(doc, x))
    } catch {}
    if (!rects?.length) rects = [{ left: innerWidth / 2, right: innerWidth / 2, top: innerHeight / 2, bottom: innerHeight / 2 }]
    place([rects[0], rects.at(-1)])
}

/** A place bookmark on the page shown, or off it when it has one. */
const toggleBookmark = () => {
    const loc = view.lastLocation
    if (!loc) return
    const index = loc.section?.current ?? sectionOf(loc.cfi)
    const here = bookmarkHere(loc.range, index)
    if (here) {
        const a = [...annotations.values()].find(x => x.id === here)
        removeAnnotation(here)
        post('annotation', { op: 'delete', annotation: { ...a, deleted: true, updated: Date.now() } })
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
            created: now, updated: now,
        }
        addAnnotation(a)
        post('annotation', { op: 'add', annotation: a })
    }
    sendRelocate(view.lastLocation)
}

// ---------------------------------------------------------------------------
// Links and footnotes
// ---------------------------------------------------------------------------

const onLink = e => {
    const { href } = e.detail
    if (String(href).startsWith(`${location.origin}`) && String(href).includes('#mg-retry-')) return
    const from = view.lastLocation
    // a note reference opens its note in a card
    const handled = footnotes.handle(view.book, e)
    if (handled) {
        handled.catch(err => {
            // not a note after all, or it could not be shown: follow it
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
    lastJumpPage = from?.pageItem?.label ?? (from?.location ? from.location.current + 1 : null)
    await view.goTo(href, { focus: true })
    post('jumped', { page: lastJumpPage })
}

let noteView = null
// The note's own view must be on the page to load: it goes in the card,
// which shows once the note is in.
footnotes.addEventListener('before-render', e => {
    const { view: nv } = e.detail
    closeNote()
    noteView = nv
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
    // the note alone, not the sections around it
    nv.renderer.setAttribute('no-continuous-scroll', '')
    nv.renderer.setAttribute('no-preload', '')
    nv.renderer.setAttribute('margin-top', '12px')
    nv.renderer.setAttribute('margin-bottom', '12px')
    nv.renderer.setAttribute('gap', '8%')
    nv.renderer.setStyles(bookStyles())
})
footnotes.addEventListener('render', e => {
    const { view: nv, href } = e.detail
    const l = options.labels
    note.querySelector('.actions').replaceChildren(
        button(l.goToNote, () => { closeNote(); jumpTo(href, view.lastLocation) }),
        button(l.close, closeNote),
    )
    // as tall as the note, up to just over half the screen
    const body = note.querySelector('.body')
    const h = nv.renderer.getContents()[0]?.doc?.documentElement?.getBoundingClientRect().height
    if (h) body.style.height = `${Math.min(Math.ceil(h) + 28, innerHeight * 0.55)}px`
    note.classList.remove('loading')
})
note.addEventListener('click', e => { if (e.target === note) closeNote() })
const closeNote = () => {
    if (note.hidden) return
    note.hidden = true
    noteView?.close?.()
    note.querySelector('.body').replaceChildren()
    noteView = null
}

// ---------------------------------------------------------------------------
// The line guide
// ---------------------------------------------------------------------------

{
    const band = guide.querySelector('.band')
    let start = null
    band.addEventListener('pointerdown', e => {
        start = { y: e.clientY, top: band.getBoundingClientRect().top }
        band.setPointerCapture(e.pointerId)
    })
    band.addEventListener('pointermove', e => {
        if (!start) return
        const top = Math.min(Math.max(0, start.top + e.clientY - start.y), innerHeight - band.offsetHeight)
        guide.style.setProperty('--y', `${top}px`)
    })
    band.addEventListener('pointerup', () => { start = null })
}

// ---------------------------------------------------------------------------
// Search and read aloud
// ---------------------------------------------------------------------------

let searchRun = 0
const search = async query => {
    const run = ++searchRun
    view.clearSearch()
    if (!query?.trim()) return
    try {
        for await (const result of view.search({ query, matchCase: false, matchDiacritics: false, matchWholeWords: false })) {
            if (run !== searchRun) return
            if (result === 'done') break
            if (result.progress != null) post('searchProgress', { progress: result.progress })
            if (result.subitems) post('searchResults', {
                query, index: result.index, label: result.label,
                items: result.subitems.map(({ cfi, excerpt }) => ({ cfi, excerpt })),
            })
        }
    } catch (e) {
        report('search', e)
    }
    if (run === searchRun) post('searchDone', { query })
}

const blocks = doc => [...doc.body?.querySelectorAll('p, li, h1, h2, h3, h4, h5, h6, blockquote, dd, dt, pre, td') ?? []]
    .filter(el => !el.querySelector('p, li, blockquote, h1, h2, h3, h4, h5, h6'))
const norm = s => (s ?? '').replace(/\s+/g, ' ').trim()

let ttsKey = null
/** Marks the block of the section on show that reads [text], and shows it. */
const ttsMark = text => {
    ttsClear()
    const want = norm(text).slice(0, 60)
    if (!want) return false
    for (const { doc, index, overlayer } of view.renderer.getContents()) {
        const el = blocks(doc).find(b => norm(b.textContent).startsWith(want))
        if (!el) continue
        const range = doc.createRange()
        range.selectNodeContents(el)
        const cfi = view.getCFI(index, range)
        ttsKey = cfi
        overlayer?.add(cfi, range, Overlayer.highlight, { color: options.theme.link })
        view.renderer.scrollToAnchor?.(range, false)
        return true
    }
    return false
}
const ttsClear = () => {
    if (!ttsKey) return
    for (const { overlayer } of view.renderer.getContents()) overlayer?.remove(ttsKey)
    ttsKey = null
}
/** The text of the first block on show, for reading aloud from here. */
const visibleText = () => {
    const range = view.lastLocation?.range
    if (!range) return ''
    const el = range.startContainer.nodeType === 1 ? range.startContainer : range.startContainer.parentElement
    return norm(el?.closest('p, li, h1, h2, h3, h4, h5, h6, blockquote, dd, dt, pre, td')?.textContent ?? range.toString())
}

// ---------------------------------------------------------------------------
// What the app calls
// ---------------------------------------------------------------------------

globalThis.reader = {
    open,
    setOptions,
    next, prev, goLeft, goRight,
    goTo: target => view.goTo(target, { focus: true }),
    goToSection: (id, fraction) => {
        const index = sectionIndex(id)
        if (index >= 0) return view.renderer.goTo({ index, anchor: () => fraction ?? 0 })
    },
    goToStored: (cfi, index) => view.goTo(toFull(cfi, index), { focus: true }),
    goToFraction: f => view.goToFraction(Math.min(Math.max(f, 0), 1)),
    goToTextStart: () => view.goToTextStart(),
    // a print page by its label, else the nth of the book's locations
    goToPage: label => {
        const want = String(label).trim().toLowerCase()
        const item = (view.book.pageList ?? []).find(p => String(p.label).trim().toLowerCase() === want)
        if (item) return view.goTo(item.href)
        const n = Number(want), total = view.lastLocation?.location?.total
        if (n > 0 && total) return view.goToFraction(Math.min((n - 1) / total, 1))
    },
    back: () => view.history.back(),
    canGoBack: () => view.history.canGoBack,
    search,
    clearSearch: () => { searchRun++; view.clearSearch() },
    addAnnotation: a => addAnnotation(a),
    removeAnnotation: id => removeAnnotation(id),
    toggleBookmark,
    details,
    ttsMark, ttsClear, visibleText,
    // a section's markup, for reading aloud a book the app cannot unzip
    sectionHtml: async index => {
        const doc = await view.book.sections[index]?.createDocument?.()
        return doc ? new XMLSerializer().serializeToString(doc) : ''
    },
    hideMenu: () => { hideMenu(); closeNote() },
    // the app closed its lookup card
    endLookup,
    // the web chapters on screen that failed, as the app comes back from
    // the source's page
    retry: () => Promise.all(view.renderer.getContents()
        .filter(c => c.doc.querySelector('.mg-error'))
        .map(c => refill(c.doc, c.index))),
}

await platformReady
post('ready', {})
if (!inApp && params.get('book')) {
    const opts = params.get('options')
    open({ url: params.get('book'), textStart: true, options: opts ? JSON.parse(opts) : {} })
}
