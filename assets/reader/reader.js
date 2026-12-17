// The book reader's page. It hosts foliate-js's <foliate-view> and the
// reader's own UI around the text: the selection and highlight menus, the
// footnote card and the line guide. It sends messages to the app with
// flutter_inappwebview's callHandler('reader', message), and the app calls
// back through window.reader. Opened in a normal browser
// (tool/reader_serve.py), it logs its messages to the console and
// window.__messages, and opens the book given by ?book=.
import './foliate/view.js'
import { Overlayer } from './foliate/overlayer.js'
import { FootnoteHandler } from './foliate/footnotes.js'
import * as CFI from './foliate/epubcfi.js'
import { CHUNK_ATTRIBUTE } from './foliate/section-chunks.js'

const params = new URLSearchParams(location.search)
const inApp = params.has('app')
const platformReady = inApp
    ? new Promise(resolve => {
        if (globalThis.flutter_inappwebview?.callHandler) resolve()
        else addEventListener('flutterInAppWebViewPlatformReady', resolve, { once: true })
    })
    : Promise.resolve()
globalThis.__messages = []

/** The last message exchanged with the app, reported with a stall. */
let lastActivity = ''

/** Sends a message of [type] to the app and returns its reply. */
const post = async (type, data = {}) => {
    const message = { ...data, type }
    if (!inApp) {
        globalThis.__messages.push(message)
        if (type !== 'relocate') console.log('[reader]', type, data)
        return globalThis.__answer?.(message) ?? null
    }
    await platformReady
    if (type !== 'stall') lastActivity = type
    return globalThis.flutter_inappwebview.callHandler('reader', message)
}

const report = (where, e) => post('error', {
    message: `${where}: ${e?.message ?? e}`,
    stack: String(e?.stack ?? '').slice(0, 1500),
})
addEventListener('error', e => {
    // Benign: the layout settled over two frames.
    if (/ResizeObserver loop/.test(e.message)) return
    report('error', e.error ?? e.message)
})
addEventListener('unhandledrejection', e => report('promise', e.reason))

// Report stalls. A page that is busy for seconds looks frozen, so each
// stall is logged with the last message exchanged with the app.
let tick = performance.now()
setInterval(() => {
    const now = performance.now()
    if (!document.hidden && now - tick > 2000)
        post('stall', { ms: Math.round(now - tick), last: lastActivity })
    tick = now
}, 500)
document.addEventListener('visibilitychange', () => { tick = performance.now() })

const $ = s => document.querySelector(s)
const bookEl = $('#book')
const menu = $('#menu')
const note = $('#note')
const guide = $('#guide')
const loading = $('#loading')
const fontsBase = new URL('fonts/', import.meta.url).href

// ---------------------------------------------------------------------------
// Options
// ---------------------------------------------------------------------------

/** How far scrolled text fades out at the top and bottom of the page. */
const scrollFade = 14

const defaults = {
    theme: { bg: '#ffffff', fg: '#1c1c1e', link: '#1a64c8', dark: false },
    font: 'original', // or a CSS font-family list
    fontZh: 'original', // a Chinese book's instead: or heiti | song | kai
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
    pageTurn: 'slide', // slide | curl | fade | none
    nativeCurl: false, // the app draws the curl (iOS, Android): see appCurl
    reducedMotion: false, // slide and curl turn at once
    taps: 'margins', // margins | forward | none
    spread: 'auto', // auto | off
    horizontal: false, // vertical books laid out horizontally
    lineGuide: false,
    instantLookup: true, // a long-pressed word opens its card at once
    lookupEdge: 'auto', // where the app puts the card: auto | top | bottom
    // New highlights use the last color and style chosen.
    highlightColor: 'yellow',
    highlightUnderline: false,
    insets: { top: 44, bottom: 40, left: 0, right: 0 },
    labels: {
        copy: 'Copy', lookup: 'Look up', translate: 'Translate',
        highlight: 'Highlight', note: 'Note', delete: 'Delete',
        goToNote: 'Go to note', close: 'Close', retry: 'Retry',
        slow: 'This chapter is taking too long to load.',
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
        src: url("${fontsBase}OpenDyslexic-Regular.otf"); }`)
    faces.push(`@font-face { font-family: "OpenDyslexic"; font-weight: 700;
        src: url("${fontsBase}OpenDyslexic-Bold.otf"); }`)
    if (isChinese()) for (const [id, names] of Object.entries(chineseFaces)) {
        const file = `url("${fontsBase}${id}")`
        faces.push(`@font-face { font-family: "mg-${id}"; font-display: block; src: ${file}; }`)
        for (const name of names) faces.push(`@font-face { font-family: "${name}";
            font-display: block; src: local("${name}"), ${file}; }`)
    }
    return faces.join('\n')
}

/** The typefaces the app can download for Chinese books (chineseFonts in
 * book_reader_options.dart), and the names those ask for them by: they leave
 * them to the device, and an iPhone has neither. */
const chineseFaces = {
    song: ['宋体', 'SimSun', 'STSong', 'Songti SC', '华文宋体'],
    kai: ['楷体', 'KaiTi', '楷体_GB2312', 'KaiTi_GB2312', 'STKaiti', 'Kaiti SC', '华文楷体'],
}

/** The typeface chosen for the open book; empty for the book's own. */
const chosenFont = () => {
    const { font, fontZh } = options
    if (!isChinese()) return font === 'original' ? '' : font
    if (fontZh === 'heiti') return '-apple-system, "PingFang SC", "Microsoft YaHei", sans-serif'
    return fontZh in chineseFaces ? `"mg-${fontZh}", serif` : ''
}

const isCJK = lang => /^(zh|ja|ko)\b/i.test(lang ?? '')

/** Whether the open book is Chinese: books often say English when they are. */
const isChinese = () => {
    const lang = view?.language?.canonical ?? ''
    const title = JSON.stringify(view?.book?.metadata?.title ?? '')
    return /^zh\b/i.test(lang) || !isCJK(lang) && /\p{Script=Han}/u.test(title)
        && !/[\p{Script=Hiragana}\p{Script=Katakana}]/u.test(title)
}

/** Returns the CSS added to each section: [before the book's, after it]. */
const bookStyles = () => {
    const o = options
    const web = kind === 'web'
    const plain = !web && !o.publisherStyles
    const own = web || plain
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
        body :where(h1, h2, h3, h4, h5, h6, em, i, strong, b, cite, small, code, kbd,
            samp, font, sub, sup, u, q, abbr, dfn, label, caption, section, article,
            aside, header, footer, nav, figure) { color: inherit !important; }
        a:any-link, a:any-link * { color: ${t.link} !important; }
        ${t.dark ? 'body [data-mg-light] { background-image: none !important; }'
        : `body [data-mg-dark] { color: #f2f2f2 !important; }
        body [data-mg-dark] a:any-link, body [data-mg-dark] a:any-link * { color: #8ab4ff !important; }`}
        ${t.dark ? `body :where(div, p, span, section, article, aside, table, tr, td, th,
            blockquote, pre, code, ul, ol, li, dl, dd, dt, header, footer, figure, figcaption)
            { background-color: transparent !important; border-color: color-mix(in srgb,
            currentColor 25%, transparent) !important; }
            hr { border-color: color-mix(in srgb, currentColor 30%, transparent) !important; }
            /* line art drawn for white paper disappears on a dark page */
            body img { background-color: #f2f2f2; }`
            : ''}
        /* black on white: its ground goes into the page's */
        body img[data-mg-ink] { ${t.dark
        ? 'background-color: #fff; filter: invert(1); mix-blend-mode: screen; opacity: .85;'
        : 'mix-blend-mode: multiply;'} }
        body img[data-mg-ink="character"] { opacity: .85; }
        ${isChinese() ? 'body { text-autospace: normal; }' : ''}
        body[data-mg-picture] { display: grid !important; align-content: center;
            min-height: 99%; }
        ${o.horizontal ? 'body, body * { writing-mode: horizontal-tb !important; }' : ''}
        ${plain ? `html, body, body :not(code, pre, kbd, samp, code *, pre *)
            { font-family: Georgia, "Iowan Old Style", "Times New Roman", serif !important; }
            body ${text} { line-height: 1.55 !important; }
            body ${block} { text-indent: 0 !important; }` : ''}
        ${chosenFont() ? `html, body, body :not(code, pre, kbd, samp, code *, pre *)
            { font-family: ${chosenFont()} !important; }` : ''}
        ${o.lineHeight > 0 ? `body ${text} { line-height: ${o.lineHeight} !important; }` : ''}
        ${o.letterSpacing ? `body { letter-spacing: ${o.letterSpacing}em !important; }` : ''}
        ${o.wordSpacing ? `body { word-spacing: ${o.wordSpacing}em !important; }` : ''}
        ${o.bold ? `body ${text} { font-weight: 600 !important; }
            body :where(b, strong, h1, h2, h3, h4, h5, h6) { font-weight: 800 !important; }` : ''}
        body ${block}${plain ? '' : ':not([data-mg-align])'} {
            text-align: ${o.justify ? 'justify' : 'start'} !important;
            hyphens: ${o.hyphenate && !isCJK(lang) ? 'auto' : 'manual'} !important;
            -webkit-hyphens: ${o.hyphenate && !isCJK(lang) ? 'auto' : 'manual'} !important;
        }
        ${plain ? '' : `body [data-mg-align="center"] { text-align: center !important; }
        body [data-mg-align="right"] { text-align: right !important; }
        body [data-mg-align="end"] { text-align: end !important; }`}
        ${o.paragraphs === 'indent' ? `body p { text-indent: ${isCJK(lang) ? 2 : 1.4}em !important;
            margin-top: 0 !important; margin-bottom: 0 !important; }
            ${isCJK(lang) ? '' : `body :is(h1, h2, h3, h4, h5, h6, hr, blockquote, figure, div:not(:has(p))) + p,
            body p:first-child { text-indent: 0 !important; }`}
            ${plain ? '' : 'body [data-mg-align="center"] { text-indent: 0 !important; }'}` : ''}
        ${o.paragraphs === 'spaced' ? `body p { text-indent: 0 !important;
            margin-top: 0 !important; margin-bottom: .9em !important; }` : ''}
        img, svg, video { max-width: 100%; }
        ::selection { background: color-mix(in srgb, ${'#0a84ff'} 35%, transparent); }`
    return [before, after]
}

/** How light [color], a computed CSS color, is, up to 255; NaN when it is
 * mostly clear. */
const lightness = color => {
    const [r, g, b, a = 1] = color.match(/[\d.]+/g)?.map(Number) ?? []
    return a >= 0.5 ? 0.299 * r + 0.587 * g + 0.114 * b : NaN
}

/** How light the book has the first text in [el]; NaN without any. */
const textLightness = el => {
    const texts = el.ownerDocument.createTreeWalker(el, NodeFilter.SHOW_TEXT)
    let node
    while ((node = texts.nextNode()) && !node.data.trim());
    return node ? lightness(el.ownerDocument.defaultView.getComputedStyle(node.parentElement).color) : NaN
}

/** Marks the lines a book centers or right-aligns, so our justify or start
 * alignment does not override them, and the boxes it paints dark, whose
 * text must not take a light theme's dark colour. What a picture behind the
 * text looks like, the text's own colour tells; one for dark text goes in a
 * dark theme. */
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
        for (const el of doc.body?.querySelectorAll('*') ?? []) {
            const { backgroundColor, backgroundImage } = doc.defaultView.getComputedStyle(el)
            const text = backgroundImage === 'none' ? NaN : textLightness(el)
            if (text >= 128 || !(text < 128) && lightness(backgroundColor) < 128)
                el.setAttribute('data-mg-dark', '')
            else if (text < 128) el.setAttribute('data-mg-light', '')
        }
    } finally {
        for (const s of ours) s.media = ''
    }
    const pictures = [...doc.body?.querySelectorAll('img, svg, video') ?? []]
    // A page that is one picture, a cover or an illustration, shows it as it
    // is, in the middle.
    if (pictures.length === 1 && !doc.body.textContent.trim())
        doc.body.setAttribute('data-mg-picture', '')
    else if (!view?.isFixedLayout) void markInk(pictures.filter(p => p.localName === 'img'))
}

/** Marks those of [imgs] that are black on white: a character no font has,
 * standing in its line, and a drawing or a table. Drawings are decoded for it
 * one at a time, away from the page's work, so a chapter full of them opens as
 * fast. */
const markInk = async imgs => {
    const known = new Map()
    const tones = img => {
        if (!known.has(img.src)) known.set(img.src, tonesOf(img))
        return known.get(img.src) ?? { white: 0, black: 0 }
    }
    // All are measured before any is marked: a mark has the page laid out anew.
    const inLine = new Set(imgs.filter(img => {
        const line = img.parentElement
        const em = parseFloat(img.ownerDocument.defaultView.getComputedStyle(line).fontSize)
        const { width, height } = img.getBoundingClientRect()
        return height && height <= 1.8 * em && width <= 2.2 * em && line.textContent.trim()
    }))
    for (const img of inLine) {
        const { white, black } = tones(img)
        if (white > 0.25 && black > 0.02) img.setAttribute('data-mg-ink', 'character')
    }
    for (const img of imgs) {
        if (inLine.has(img)) continue
        await img.decode().catch(() => {})
        const { white, black } = tones(img)
        // Mostly paper and hardly any gray: not a photo, nor a shaded face,
        // which nobody wants to see as a negative.
        if (white >= 0.75 && white + black >= 0.85 && black > 0.003)
            img.setAttribute('data-mg-ink', 'drawing')
    }
}

/** How much of [img] is white and how much black; null when it has color or
 * can't be read (not loaded, or another site's). */
const tonesOf = img => {
    const size = 64
    const all = size * size
    const sample = Object.assign(document.createElement('canvas'), { width: size, height: size })
        .getContext('2d', { willReadFrequently: true })
    sample.imageSmoothingEnabled = false
    sample.fillStyle = '#fff'
    sample.fillRect(0, 0, size, size)
    try {
        sample.drawImage(img, 0, 0, size, size)
        const { data } = sample.getImageData(0, 0, size, size)
        let white = 0, black = 0, color = 0
        for (let i = 0; i < data.length; i += 4) {
            const [r, g, b] = [data[i], data[i + 1], data[i + 2]]
            if (Math.max(r, g, b) - Math.min(r, g, b) > 48) color++
            if (g > 200) white++
            else if (g < 128) black++
        }
        return color > all * 0.02 ? null : { white: white / all, black: black / all }
    } catch {
        return null
    }
}

/** Sets attribute [name] on [el] to [value] (null removes it), only when it
 * changes: the paginator lays the book out again on every set, even to the
 * same value. */
const setAttribute = (el, name, value) => {
    if (value == null) {
        if (el.hasAttribute(name)) el.removeAttribute(name)
    } else if (el.getAttribute(name) !== value) el.setAttribute(name, value)
}

const applyLayout = () => {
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
    setAttribute(r, 'max-inline-size', o.maxWidth > 0 ? `${o.maxWidth}px` : '9999px')
    // One column when scrolling, otherwise lines get twice as long.
    setAttribute(r, 'max-column-count', o.view === 'scrolled' || o.spread === 'off' ? '1' : '2')
    setAttribute(r, 'no-continuous-scroll', o.view === 'scrolled' && !o.continuous ? '' : null)
    // Scrolled text fades out where it meets the chapter's name and the
    // progress line, in a strip short enough to leave the text its room.
    setAttribute(r, 'scroll-fade', o.view === 'scrolled' ? `${scrollFade}px` : null)
    // The paginator animates slide and curl; fade is done in onRelocate. When
    // the app draws the curl, the page turns at once and its drags are the
    // app's.
    const own = appCurl()
    const layered = !own && !o.reducedMotion && (o.pageTurn === 'slide' || o.pageTurn === 'curl')
    setAttribute(r, 'animated', layered ? '' : null)
    setAttribute(r, 'turn-style', layered ? o.pageTurn : null)
    setAttribute(r, 'no-swipe', own ? '' : null)
}

/** Whether the app draws the page curl, over a capture of the page: on iOS
 * and Android, for pages that reflow (book_curl.dart). */
const appCurl = () => options.nativeCurl && options.pageTurn === 'curl'
    && options.view !== 'scrolled' && !view?.isFixedLayout

/** The CSS last applied. setStyles reflows every loaded section, so an
 * unchanged style is not applied again. */
let appliedStyles = null
const applyStyles = () => {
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

const applyGuide = () => {
    guide.hidden = !options.lineGuide
    const px = 16 * options.fontSize / 100 * (options.lineHeight || 1.55)
    guide.style.setProperty('--h', `${Math.round(px * 2.1)}px`)
}

const setOptions = (next = {}) => {
    const { link, dark } = options.theme
    options = {
        ...options, ...next,
        theme: { ...options.theme, ...next.theme },
        insets: { ...options.insets, ...next.insets },
        labels: { ...options.labels, ...next.labels },
    }
    applyTheme()
    applyLayout()
    applyGuide()
    applyStyles()
    // openBook sets the options before the view has its renderer.
    if (link !== options.theme.link && view?.renderer) view.redrawSearch()
    // The read-aloud marks take the theme's colour.
    if (ttsUnit && (link !== options.theme.link || dark !== options.theme.dark)) showVoice(true)
}

// ---------------------------------------------------------------------------
// The book
// ---------------------------------------------------------------------------

let view
let kind = 'book' // or 'web'
const footnotes = new FootnoteHandler()
const annotations = new Map() // full CFI -> annotation
// Never, not the page's first moment: a tap then would be swallowed.
let lastTapOnAnnotation = -Infinity
let selectionCleared = -Infinity

// While set, a web novel's search only covers the chapters already loaded.
let searchingLoaded = false

/** The mark of the chapter the reader is waiting for: its timer. */
let waiting = null

const hideLoading = () => {
    clearTimeout(waiting?.timer)
    waiting = null
    loading.hidden = true
}

/** Puts [title] in the middle of the page if [turn], a move to a chapter still
 * being fetched, has not finished within a moment. It goes when [turn] ends
 * or the page relocates. */
const watchLoading = (title, turn) => {
    if (waiting) return
    const mine = waiting = {
        timer: setTimeout(() => {
            loading.querySelector('.title').textContent = title ?? ''
            loading.hidden = false
        }, 400),
    }
    const done = () => { if (waiting === mine) hideLoading() }
    turn.then(done, done)
}

/** Watches [turn] to the chapter [step] away: at a chapter's edge it waits
 * for the chapters being fetched ahead. */
const watchTurn = (step, turn) => {
    if (view.book.isFetching?.()) watchLoading(view.book.toc[view.renderer.primaryIndex + step]?.label, turn)
    return turn
}

/** Wraps a web novel as a foliate book: each chapter is a section whose
 * HTML is requested from the app when it comes into view, and for the next
 * ones ahead. */
const makeWebBook = ({ sections, title, language }) => {
    const cache = new Map()
    const fetchHtml = (index, forget) => {
        // Time out: a source that never answers would block every page turn.
        let timer
        const late = new Promise((_, reject) => {
            timer = setTimeout(() => reject(new Error(options.labels.slow)), 45000)
        })
        return Promise.race([post('section', { index }), late]).then(page => {
            if (typeof page !== 'string') throw new Error('no text')
            return page
        }).catch(e => {
            forget?.()
            const text = s => String(s).replace(/[<&]/g, '')
            return `<!DOCTYPE html><html><body><p class="mg-error">${
                text(e?.message ?? e)}</p><p><a href="#mg-retry-${index}">${
                text(options.labels.retry)}</a></p></body></html>`
        }).finally(() => clearTimeout(timer))
    }
    const pending = new Set()
    const html = index => {
        if (!cache.has(index)) {
            const fetched = fetchHtml(index, () => cache.delete(index))
            cache.set(index, fetched)
            pending.add(index)
            fetched.finally(() => pending.delete(index))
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
            // A chapter can be loaded twice (the page and a footnote card).
            load: async () => {
                const fetched = html(i)
                // The paginator hides the page when it jumps to a chapter not
                // yet loaded; for one fetched ahead it leaves the page shown.
                queueMicrotask(() => {
                    if (view?.renderer?.shadowRoot?.getElementById('container')?.style.opacity === '0')
                        watchLoading(s.title, fetched)
                })
                const url = URL.createObjectURL(new Blob([await fetched], { type: 'text/html' }))
                if (!urls.has(i)) urls.set(i, new Set())
                urls.get(i).add(url)
                return url
            },
            unload: () => {
                for (const url of urls.get(i) ?? []) URL.revokeObjectURL(url)
                urls.delete(i)
            },
            // Searching loaded chapters only gives the others an empty document.
            createDocument: async () => new DOMParser().parseFromString(
                searchingLoaded && !cache.has(i) ? '<!DOCTYPE html><html><body></body></html>'
                    // A search reads every chapter once and keeps none of them.
                    : await (cache.get(i) ?? fetchHtml(i)),
                'text/html'),
            // Resolve in-chapter links ("#note1") against this chapter.
            resolveHref: href => String(href).startsWith('#') ? `${i}${href}` : href,
        })),
        resolveHref: href => {
            const [i, frag] = String(href).split('#')
            const index = i === '' ? NaN : Number(i)
            if (!Number.isInteger(index)) return null
            return { index, anchor: frag ? doc => doc.getElementById(frag) : () => 0 }
        },
        splitTOCHref: href => String(href).split('#'),
        getTOCFragment: (doc, id) => doc.getElementById(id),
        isExternal: href => /^[a-z][\w+.-]*:/i.test(href),
        retry: html, // a failed one is not in the cache
        isFetching: () => pending.size > 0,
    }
}

/** Web novels store positions relative to their chapter; these convert
 * between that and a CFI for the whole book. */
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

/** The print page label at the start of each section, for the contents. */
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

const open = async book => {
    try {
        await openBook(book)
    } catch (e) {
        post('failed', { message: String(e?.message ?? e), name: e?.name ?? '' })
    }
}

/** Where [position] is: an exact spot; else a section and the text read aloud
 * there, or the fraction read in it (as stored before 0.9.108). */
const placeOf = async position => {
    if (position?.cfi) return view.resolveNavigation(toFull(position.cfi, position.index))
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

// The place asked for in a web chapter that could not be fetched, for when it
// is.
let unplaced = null

const goToPlace = place => view.renderer.goTo({
    index: place.index,
    anchor: doc => {
        if (!doc.querySelector('p.mg-error')) return place.anchor?.(doc)
        unplaced = place
        return 0
    },
})

const openBook = async ({ url, sections, title, language, position, textStart,
    annotations: list, options: next } = {}) => {
    kind = sections ? 'web' : 'book'
    if (view) { ttsClear(); view.close(); view.remove() }
    annotations.clear()
    appliedStyles = null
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
    view.addEventListener('create-overlay', e => drawSection(e.detail.index))
    setOptions(next)
    await view.open(kind === 'web'
        ? makeWebBook({ sections, title, language }) : url)
    // The view's relocate event lacks the reason and the section fraction.
    view.renderer.addEventListener('relocate', e => {
        sectionFraction = e.detail.fraction ?? 0
        pageShare = e.detail.size ?? 0
        lastReason = e.detail.reason ?? null
        relocations++
        // A new layout moves the page too, but not away from the voice.
        if (ttsAim && !ttsMoving && lastReason !== 'anchor') setAway(!aimShown())
    })
    view.renderer.addEventListener('scroll', () => { if (!ttsMoving) movedAt = performance.now() })
    applyLayout()
    applyStyles()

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
    tickFractions = ticks.map(x => x.f).sort((a, b) => a - b)

    // Without a place, or with one that no longer resolves, the start of the
    // text or the book opens.
    unplaced = null
    try {
        const place = await placeOf(position)
        if (place) await goToPlace(place)
        else await view.init({ showTextStart: !!textStart })
    } catch (e) {
        report('position', e)
        await view.init({ showTextStart: true })
    }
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

/** Moves the contents items that share a section to where they are in it,
 * by the share of its text before each, and tells the app. */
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
    tickFractions = ticks.map(x => x.f).sort((a, b) => a - b)
    post('ticks', { ticks })
    // What is left of the chapter, now that its end is known.
    if (opened.lastLocation) sendRelocate(opened.lastLocation)
}

/** The id the app stores for section [index]: the spine idref for an EPUB. */
const sectionIdOf = index => {
    const href = view.book.sections[index]?.id
    return view.book.resources?.getItemByHref?.(href)?.id ?? href ?? `${index}`
}

/** Finds a section by id: its path in foliate, or its manifest id. */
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

/** Gets the cover and details from the app, for books whose metadata
 * foliate can't read (Kindle, FB2). */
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
let pageShare = 0 // of the section, when paged
let lastReason = null

const onRelocate = e => {
    const d = e.detail
    hideMenu()
    hideLoading()
    // The looked-up words' section is gone: so is their card.
    if (lookup && !inNote(lookup.doc) && !view.renderer.getContents().some(c => c.doc === lookup.doc)) closeLookup()
    if (options.pageTurn === 'fade' && !options.reducedMotion && d.reason === 'page') {
        bookEl.classList.remove('fade')
        void bookEl.offsetWidth
        bookEl.classList.add('fade')
    }
    // The renderer's relocate, which has the section fraction, comes after.
    queueMicrotask(() => sendRelocate(d, lastReason))
}

const textBytes = new WeakMap()

/** Minutes left in a web chapter at 1600 bytes of text a minute, the unit of
 * an EPUB's sizes, from the text on screen; the rest of the book is unknown. */
const webTime = index => {
    const doc = view.renderer.getContents().find(c => c.index === index)?.doc
    if (!doc?.body) return null
    if (!textBytes.has(doc)) textBytes.set(doc, new TextEncoder().encode(doc.body.textContent).length)
    const bytes = textBytes.get(doc)
    return bytes ? { section: bytes * (1 - sectionFraction) / 1600, total: null } : null
}

// Where the book's contents items start, as fractions of the book.
let tickFractions = []

/** The book's chapter figures at [d]: the time and pages left up to the next
 * contents item, which is not the section's end when a file holds several
 * chapters or a chapter spans files. Without a contents list, the section's
 * own. */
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
    return {
        time: { ...d.time, section: fraction < 1 ? total * left / (1 - fraction) : 0 },
        pagesLeft: toEnd,
    }
}

/** Whether the end of the web chapter [index] is on the screen. */
const endShown = index => {
    const r = view.renderer
    if (!r.scrolled) return sectionFraction + pageShare > 0.999
    const frame = r.getContents().find(c => c.index === index)?.doc.defaultView?.frameElement
    return !!frame && frame.getBoundingClientRect().bottom
        <= r.shadowRoot.getElementById('container').getBoundingClientRect().bottom + 2
}

const sendRelocate = (d, reason = 'refresh') => {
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
        stored: toStored(d.cfi, index, d.range),
        index,
        sectionId: sectionIdOf(index),
        fraction: d.fraction ?? 0,
        start,
        sectionFraction,
        // A web novel's chapter sizes are unknown, so foliate's counts are made up.
        location: kind === 'web' ? null : d.location ?? null,
        time: chapter ? chapter.time : webTime(index),
        toc: d.tocItem ? { label: d.tocItem.label?.trim() ?? '', href: d.tocItem.href ?? '' } : null,
        printPage: d.pageItem?.label ?? null,
        pagesLeft: chapter?.pagesLeft ?? (pages ? Math.max(0, pages - page - 1) : null),
        atEnd: !!r?.atEnd,
        atStart: !!r?.atStart,
        reason,
        bookmark: bookmarkHere(d.range, index),
        ...(failed ? { failed } : kind === 'web' && endShown(index) ? { sectionEnd: true } : {}),
    })
}

const bookmarksHere = (range, index) => {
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

const bookmarkHere = (range, index) => bookmarksHere(range, index)[0] ?? null

// ---------------------------------------------------------------------------
// A section as it loads: taps, keys, the selection
// ---------------------------------------------------------------------------

const onLoad = ({ detail: { doc, index } }) => {
    markAlignment(doc)
    bindTouches(doc, doc)
    doc.addEventListener('keydown', onKey)
    doc.addEventListener('selectionchange', () => onSelection(doc, index))
    doc.addEventListener('touchstart', () => { touchDownAt = performance.now() }, { passive: true })
    doc.addEventListener('touchend', () => { touchUpAt = performance.now() }, { passive: true })
    doc.addEventListener('contextmenu', e => e.preventDefault())
    bindRetry(doc, index)
}

/** Sends the taps and drags that land on [target] to the tap zones and the
 * app's curl, as [doc] sees them. */
const bindTouches = (target, doc) => {
    target.addEventListener('click', e => setTimeout(() => onTap(e, doc), 0))
    target.addEventListener('touchstart', e => onPinchStart(e, doc), { passive: true })
    // Before the paginator's and the curl's, which a pinch holds still.
    target.addEventListener('touchmove', e => onPinchMove(e, doc), { capture: true, passive: false })
    target.addEventListener('touchend', onPinchEnd, { passive: true })
    target.addEventListener('touchcancel', onPinchEnd, { passive: true })
    target.addEventListener('touchstart', e => onCurlStart(e, doc), { passive: true })
    target.addEventListener('touchmove', e => onCurlMove(e, doc), { passive: false })
    target.addEventListener('touchend', () => onCurlEnd(doc, false), { passive: true })
    target.addEventListener('touchcancel', () => onCurlEnd(doc, true), { passive: true })
    for (const type of ['touchstart', 'touchmove', 'touchend'])
        target.addEventListener(type, () => { movedAt = performance.now() }, { passive: true })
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

/** Fetches a failed web chapter again and puts it into its page. Going to
 * the section again would show the same error, since foliate keeps loaded
 * sections. */
const refill = async (doc, index) => {
    view.book.retry?.(index)
    const fetched = view.book.sections[index].createDocument()
    const here = () => view.lastLocation?.section?.current === index
    if (here()) watchLoading(view.book.toc[index]?.label, fetched)
    const page = await fetched
    if (!doc.querySelector('p.mg-error')) return // another retry was first
    doc.head.append(...[...page.head.querySelectorAll('style')].map(n => doc.importNode(n, true)))
    // Put among the old text before that goes: foliate measures the pages by a
    // range over the body, which would end up empty.
    const old = [...doc.body.childNodes]
    old[0].after(...[...page.body.childNodes].map(n => doc.importNode(n, true)))
    for (const n of old) n.remove()
    textIndexes.delete(doc)
    textBytes.delete(doc)
    if (ttsUnit?.doc === doc) eraseVoice()
    markAlignment(doc)
    bindRetry(doc, index)
    drawSection(index)
    if (!here()) return
    const place = unplaced
    unplaced = null
    if (place?.index === index) {
        view.renderer.render() // measures the chapter that replaced the error
        await goToPlace(place)
    } else sendRelocate(view.lastLocation) // no longer a failed chapter
}

const frameOf = doc => doc.defaultView?.frameElement

/** Converts [rect] from [doc]'s coordinates to this page's, where a page of a
 * fixed-layout book is drawn scaled. */
const outerRect = (doc, rect) => {
    const frame = frameOf(doc)
    const { left, top, width } = frame?.getBoundingClientRect() ?? { left: 0, top: 0 }
    const scale = frame?.offsetWidth ? width / frame.offsetWidth : 1
    return {
        left: left + rect.left * scale, right: left + rect.right * scale,
        top: top + rect.top * scale, bottom: top + rect.bottom * scale,
    }
}

/** The place in this page of a tap or a touch in [doc]. */
const pagePoint = (doc, { clientX: x, clientY: y }) => {
    const { left, top } = outerRect(doc, { left: x, right: x, top: y, bottom: y })
    return { x: left, y: top }
}

/** Whether [img] is the page itself, whose tap shows the app's bars: in a
 * fixed layout, or filling the screen where two fingers can open it. */
const isPage = (doc, img) => {
    const { left, right, top, bottom } = outerRect(doc, img.getBoundingClientRect())
    return view.isFixedLayout || !!navigator.maxTouchPoints
        && (right - left) * (bottom - top) > innerWidth * innerHeight * 0.6
}

/** The edge where a tap at [x] turns the page; null in the middle, or where
 * taps turn none. */
const edgeAt = x => options.taps === 'none' ? null
    : x < innerWidth * 0.3 ? 'left' : x > innerWidth * 0.7 ? 'right' : null

const onTap = (e, doc) => {
    if (e.defaultPrevented) return
    if (e.target?.closest?.('a[href]')) return
    if (performance.now() - lastTapOnAnnotation < 400) return
    if (lookup) {
        // Wait for a second click that selects another word.
        lookupEnding(300)
        return
    }
    if (!menu.hidden || performance.now() - selectionCleared < 350) {
        hideMenu()
        return
    }
    const sel = doc.getSelection()
    if (sel && !sel.isCollapsed) return
    const edge = edgeAt(pagePoint(doc, e).x)
    if (!edge) {
        const img = e.target?.closest?.('img, image')
        if (img && !isPage(doc, img)) zoomImage(img)
        else post('chrome')
        return
    }
    // A page turned from an edge hides the app's bars.
    post('edgeTap')
    if (appCurl()) {
        const rtl = view.book.dir === 'rtl'
        const forward = options.taps === 'forward' || (edge === 'right') !== rtl
        return post('curl', { phase: 'tap', forward, rtl })
    }
    if (options.taps === 'forward') return next()
    return edge === 'left' ? goLeft() : goRight()
}

// ---------------------------------------------------------------------------
// The app's page curl: drags reported, pages turned at once when asked
// ---------------------------------------------------------------------------

/** The drag under way, from touchstart; `on` once it is a page turn. */
let curlDrag = null

/** How many times the page has moved: turnNow tells a turn from one the
 * paginator ignored (locked, or the next section still rendering). */
let relocations = 0

/** When the reader last touched, turned or scrolled the page. */
let movedAt = -Infinity

const onCurlStart = (e, doc) => {
    // A second finger ends the drag the app has been told about.
    if (curlDrag?.on) post('curl', { phase: 'cancel', ...curlDrag.last })
    curlDrag = null
    if (!appCurl() || e.touches.length !== 1 || lookup || !menu.hidden) return
    const p = pagePoint(doc, e.touches[0])
    curlDrag = { doc, start: p, last: p, at: performance.now(), v: 0, on: false }
}

const onCurlMove = (e, doc) => {
    const d = curlDrag
    if (!d || d.doc !== doc) return
    const sel = doc.getSelection()
    if (sel && !sel.isCollapsed) {
        if (d.on) post('curl', { phase: 'cancel', ...d.last })
        curlDrag = null
        return
    }
    const p = pagePoint(doc, e.touches[0])
    const now = performance.now()
    if (!d.on) {
        // Sideways, and far enough not to be a tap or a press.
        const dx = p.x - d.start.x, dy = p.y - d.start.y
        if (Math.abs(dx) < 12 || Math.abs(dx) < Math.abs(dy) * 1.2) return
        d.on = true
        hideMenu()
        const rtl = view.book.dir === 'rtl'
        post('curl', { phase: 'start', ...d.start, forward: (dx < 0) !== rtl, rtl })
    }
    e.preventDefault()
    d.v = (p.x - d.last.x) / Math.max(1, now - d.at)
    d.last = p
    d.at = now
    post('curl', { phase: 'move', ...p })
}

const onCurlEnd = (doc, cancelled) => {
    const d = curlDrag
    if (!d || d.doc !== doc) return
    curlDrag = null
    if (!d.on) return
    // A finger that rested before lifting has no flick.
    const v = performance.now() - d.at > 80 ? 0 : d.v
    post('curl', { phase: cancelled ? 'cancel' : 'end', ...d.last, v })
}

/** Turns the page at once, under the app's curl. Resolves once the new page
 * is painted, with whether there was one. */
const turnNow = async forward => {
    movedAt = performance.now()
    hideMenu()
    if (forward && view.renderer.atEnd) {
        post('end')
        return false
    }
    if (!forward && view.renderer.atStart) return false
    const moves = relocations
    const turn = forward ? watchTurn(1, view.next()) : watchTurn(-1, view.prev())
    // To a chapter still being fetched: the curl lets go of the page, which
    // turns by itself once the chapter is there.
    await (view.book.isFetching?.() ? Promise.race([turn, new Promise(r => setTimeout(r, 400))]) : turn)
    // Counted before painting, so a move from elsewhere has no time to count.
    const moved = relocations !== moves
    await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))
    return moved
}

const atEndThen = async go => {
    if (view.renderer.atEnd) {
        post('end')
        return
    }
    await go()
}
const next = () => {
    movedAt = performance.now()
    return atEndThen(() => watchTurn(1, view.next()))
}
const prev = () => {
    movedAt = performance.now()
    return watchTurn(-1, view.prev())
}
const goLeft = () => view.book.dir === 'rtl' ? next() : prev()
const goRight = () => view.book.dir === 'rtl' ? prev() : next()

const onKey = e => {
    if (e.defaultPrevented || e.altKey) return
    const mod = e.ctrlKey || e.metaKey
    const scrolled = options.view === 'scrolled'
    if (mod && e.key === 'f') { e.preventDefault(); post('search'); return }
    if (mod) return
    // Like a tap, the first page-turn key closes the card.
    const turns = ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', ' ']
    if (lookup && turns.includes(e.key)) { e.preventDefault(); closeLookup(); return }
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

const sourceOf = img => img.currentSrc || img.src || img.getAttribute?.('href')
    || img.getAttributeNS?.('http://www.w3.org/1999/xlink', 'href')

/** Opens [img] in the app's viewer once [ready]: as a whole, or where [at]
 * has it. */
const zoomImage = async (img, at, ready) => {
    try {
        const src = sourceOf(img)
        if (!src) return
        // The page can only fetch from its own origin; the app downloads web images.
        const elsewhere = /^https?:/i.test(src) && new URL(src).origin !== location.origin
        const blob = elsewhere ? null : await (await fetch(src)).blob()
        const picture = blob ? { data: await toBase64(blob) } : { url: src }
        await ready
        await post('image', { ...picture, at })
    } catch (e) {
        report('image', e)
    }
}

// ---------------------------------------------------------------------------
// A picture under two fingers: a copy over the page follows them, and the
// app's viewer opens where they leave it
// ---------------------------------------------------------------------------

/** The pinch under way: the picture, its copy in [layer], the copy's [box]
 * unscaled, where the fingers took hold ([from]) and where it is now. */
let pinch = null

/** The middle of [e]'s two touches, and how far apart they are. */
const twoFingers = (e, doc) => {
    const [a, b] = [...e.touches].map(touch => pagePoint(doc, touch))
    return {
        x: (a.x + b.x) / 2, y: (a.y + b.y) / 2,
        apart: Math.max(1, Math.hypot(a.x - b.x, a.y - b.y)),
    }
}

const onPinchStart = (e, doc) => {
    if (pinch || e.touches.length !== 2) return
    const [a, b] = e.touches
    const between = doc.elementFromPoint((a.clientX + b.clientX) / 2, (a.clientY + b.clientY) / 2)
    const img = [a.target, b.target, between]
        .map(node => node?.closest?.('img, image')).find(found => found && sourceOf(found))
    if (!img) return
    hideMenu()
    post('pinch', { on: true })
    const { left, right, top, bottom } = outerRect(doc, img.getBoundingClientRect())
    const layer = document.createElement('div')
    layer.id = 'picture'
    const copy = new Image()
    copy.src = sourceOf(img)
    layer.append(copy)
    document.body.append(layer)
    const p = pinch = {
        img, layer, copy, from: twoFingers(e, doc),
        box: { left, top, width: right - left, height: bottom - top },
    }
    hold(p, 1, left, top)
    copy.decode().then(() => {
        if (layer.isConnected) img.style.visibility = 'hidden'
    }, () => {})
}

/** Puts [p]'s copy at [left], [top], [scale] times its size on the page. */
const hold = (p, scale, left, top) => {
    Object.assign(p, { scale, left, top })
    const { box, copy, layer } = p
    for (const side in box) copy.style[side] = `${box[side]}px`
    copy.style.transform = `translate(${left - box.left}px, ${top - box.top}px) scale(${scale})`
    layer.style.setProperty('--shade', Math.min(1, Math.max(0, (scale - 1) * 2)))
}

const onPinchMove = (e, doc) => {
    if (!pinch) return
    if (e.cancelable) e.preventDefault()
    e.stopImmediatePropagation()
    if (pinch.ended || e.touches.length !== 2) return
    const { box, from } = pinch
    const now = twoFingers(e, doc)
    const scale = Math.max(0.7, now.apart / from.apart)
    // The spot taken hold of stays between the fingers.
    hold(pinch, scale, now.x - (from.x - box.left) * scale, now.y - (from.y - box.top) * scale)
}

const onPinchEnd = e => {
    if (!pinch) return
    if (!pinch.ended) {
        pinch.ended = true
        void letGo(pinch)
    }
    // A finger still down moves nothing.
    if (!e.touches.length) pinch = null
}

const letGo = async p => {
    const { img, layer, copy, box } = p
    const remove = () => {
        if (!layer.isConnected) return
        layer.remove()
        img.style.visibility = ''
        post('pinch', { on: false })
    }
    layer.onclick = remove
    layer.classList.add('settle')
    const settled = new Promise(r => setTimeout(r, 200))
    const { naturalWidth: w, naturalHeight: h } = copy
    if (!w || p.scale < 1.1) {
        hold(p, 1, box.left, box.top)
        return settled.then(remove)
    }
    // As the viewer has it: the whole picture at least, no gap along an edge.
    const onPage = Math.min(box.width / w, box.height / h)
    const across = innerWidth / w, down = innerHeight / h
    const scale = Math.min(Math.max(onPage * p.scale, Math.min(across, down)), Math.max(across, down) * 4)
    const middle = (at, size, shown, room) => {
        const spare = (shown - room) / 2
        return spare <= 0 ? room / 2 : Math.min(room / 2 + spare, Math.max(room / 2 - spare, at + size / 2))
    }
    const x = middle(p.left, box.width * p.scale, w * scale, innerWidth)
    const y = middle(p.top, box.height * p.scale, h * scale, innerHeight)
    const grown = scale / onPage
    hold(p, grown, x - box.width * grown / 2, y - box.height * grown / 2)
    layer.style.setProperty('--shade', 1)
    await zoomImage(img, { scale, x, y }, settled)
    // Once the viewer covers it.
    setTimeout(remove, 300)
}

// ---------------------------------------------------------------------------
// The menu by a selection: Copy, Look up or Translate, Highlight, Read aloud
// ---------------------------------------------------------------------------

let selectionTimer
let menuFor = null // { doc, index, range } or { annotation }
// The open lookup card, if any: { doc, text, range, marked }. The words
// looked up stay selected, or get a light mark once iOS clears the
// selection. A new selection updates the card; a tap on the page closes it.
let lookup = null
let lookupTimer
let lookupDeadline = Infinity
// On iOS a tap on the menu can clear the book's selection; that should not
// close the card.
let menuTapAt = -Infinity
// The last touch on the page, to tell a tap from a long press elsewhere.
let touchDownAt = -Infinity
let touchUpAt = -Infinity
const LOOKUP_MARK = 'mg-lookup'

const CJK = /[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]/u

/** Whether [text] is a single word, which opens the card without the menu.
 * Chinese and Japanese have no spaces, so a run of them counts as one word
 * only up to the dictionary's length. */
const isWord = text => /^[\p{L}\p{M}\p{N}'’-]+$/u.test(text)
    && (CJK.test(text) ? [...text].length <= 8 : text.length <= 24)

/** Whether [text] has a letter or digit: punctuation alone has nothing to
 * look up or translate. */
const hasWords = text => /[\p{L}\p{N}]/u.test(text)

/** Whether [text] is short enough for a dictionary, as the app decides:
 * three words at most, or eight characters of Chinese, Japanese or Korean. */
const isShort = text => CJK.test(text)
    ? [...text].length <= 8
    : text.length <= 60 && text.split(/\s+/).length <= 3

const onSelection = (doc, index) => {
    clearTimeout(selectionTimer)
    const collapsed = doc.getSelection()?.isCollapsed ?? true
    // Keep the card while a new selection is being made.
    if (lookup && !collapsed) keepLookup()
    selectionTimer = setTimeout(() => {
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
            // A tap that clears the selection may fire no click, nor even a
            // touch. A long press on another word clears it too, then selects
            // the new word once held: the card waits while a finger is down.
            if (lookup?.doc === doc) lookupEnding(touchDownAt > touchUpAt ? 1200 : 100)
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

const langOf = doc => doc.documentElement.lang || view.language?.canonical || ''

/** The longer words of a short Chinese or Japanese [text], which has no
 * spaces to tell them by. */
const wordsIn = text => {
    if (!CJK.test(text) || !isShort(text) || !Intl.Segmenter) return []
    return [...new Intl.Segmenter('zh', { granularity: 'word' }).segment(text)]
        .filter(s => s.isWordLike && s.segment.length > 1).map(s => s.segment)
}

/** [f]'s answer, or [fallback] when it throws. */
const tryOr = (f, fallback) => {
    try {
        return f()
    } catch (e) {
        report('lookup', e)
        return fallback
    }
}

/** Whether the card is open for the words at [range] in [doc]. */
const isLookedUp = (doc, range) => {
    if (lookup?.doc !== doc) return false
    try {
        return lookup.range.compareBoundaryPoints(Range.START_TO_START, range) === 0
            && lookup.range.compareBoundaryPoints(Range.END_TO_END, range) === 0
    } catch {
        return false
    }
}

/** Opens the app's lookup card for [range], keeping it selected. */
const lookUp = (doc, index, range) => {
    keepLookup()
    hideMenu()
    const text = selectionText(range)
    if (!hasWords(text)) return
    // The same words again, as iOS reselects them, change nothing; the same
    // word elsewhere is a new lookup.
    if (isLookedUp(doc, range)) return
    // All of it before the lookup starts: a section that has just unloaded
    // throws, which must not leave a lookup without a card.
    const rects = tryOr(() => [...range.getClientRects()]
        .filter(r => r.width || r.height).map(r => outerRect(doc, r)), [])
    const { context, contextAt } = tryOr(() => sentenceOf(range), { context: text, contextAt: 0 })
    // A note's words have no place in the book to come back to.
    const cfi = inNote(doc) ? null : tryOr(() => toStored(view.getCFI(index, range), index, range), null)
    unmarkLookup()
    lookup = { doc, text, range, marked: null }
    const top = rects[0]?.top, bottom = rects.at(-1)?.bottom
    post('lookup', {
        text, context, contextAt,
        lang: langOf(doc),
        words: wordsIn(text),
        // Show the card on the other half of the screen, clear of the words.
        lower: rects.length > 0 && (top + bottom) / 2 > innerHeight / 2,
        top, bottom,
        // Where the word was found, stored like a highlight's position.
        index, cfi,
    })
}

/** Closes the card in [ms] unless a new selection comes first, but never
 * later than a close already scheduled. */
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

/** Lightly marks the looked-up words once iOS has cleared the selection. */
const markLookup = () => {
    if (!lookup || lookup.marked) return
    const overlayer = view.renderer.getContents().find(c => c.doc === lookup.doc)?.overlayer
    overlayer?.add(LOOKUP_MARK, lookup.range, Overlayer.highlight, { color: options.theme.link })
    lookup.marked = overlayer ?? null
}

const unmarkLookup = () => {
    lookup?.marked?.remove(LOOKUP_MARK)
    if (lookup) lookup.marked = null
}

const endLookup = () => {
    keepLookup()
    unmarkLookup()
    const doc = lookup?.doc
    lookup = null
    doc?.getSelection()?.removeAllRanges()
    selectionCleared = performance.now()
}

/** Closes the lookup card, as the menu's other buttons do. */
const closeLookup = () => {
    if (!lookup) return
    endLookup()
    post('lookupClose')
}

const button = (label, action, cls) => {
    const b = document.createElement('button')
    b.type = 'button'
    b.textContent = label
    if (cls) b.className = cls
    // A finger's touch is the button's alone: iOS gives its selection handles
    // the touches around them, and a tap takes the selection, and the menu
    // with it, before its click comes.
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

/** Shows the menu [gap] over the words at [rects], or under them where there
 * is no room or [under] asks for it. */
const place = (rects, gap = 10, under = false) => {
    menu.hidden = false
    // A fixed menu shrinks to the room right of its old left edge.
    menu.style.left = '0'
    menu.style.top = '0'
    const m = menu.getBoundingClientRect()
    const first = rects[0], last = rects.at(-1)
    const top = options.insets.top + 4
    const bottom = innerHeight - options.insets.bottom - 4
    const places = [first.top - m.height - gap, last.bottom + gap]
    const y = (under ? places.reverse() : places).find(y => y >= top && y + m.height <= bottom)
        ?? Math.max(top, (first.top + last.bottom - m.height) / 2)
    const cx = (Math.min(first.left, last.left) + Math.max(first.right, last.right)) / 2
    const x = Math.min(Math.max(8, cx - m.width / 2), innerWidth - m.width - 8)
    menu.style.left = `${Math.round(x)}px`
    menu.style.top = `${Math.round(y)}px`
}

/** [text] without soft hyphens and zero-width characters, whitespace
 * collapsed. */
const squash = text => text.replace(/[\u00AD\u200B\u2060\uFEFF]/g, '').replace(/\s+/g, ' ')

/** The text of [node], leaving out ruby readings. */
const plainText = node => {
    const copy = node.cloneNode(true)
    copy.querySelectorAll('rt, rp').forEach(e => e.remove())
    return copy.textContent
}

const rangeText = range => plainText(range.cloneContents())

const selectionText = range => squash(rangeText(range)).trim()

const BLOCKS = new Set(['P', 'DIV', 'LI', 'DD', 'DT', 'BLOCKQUOTE', 'PRE', 'TR', 'H1', 'H2', 'H3', 'H4', 'H5', 'H6'])

/** The text of [range] to copy: spaces collapsed, a line break between
 * paragraphs. */
const copyText = range => {
    let out = ''
    const walk = node => {
        if (node.nodeType === 3) out += node.data.replace(/\s+/g, ' ')
        else if (node.nodeName === 'RT' || node.nodeName === 'RP') return
        else if (node.nodeName === 'BR') out += '\n'
        else {
            const block = BLOCKS.has(node.nodeName)
            if (block) out += '\n'
            node.childNodes.forEach(walk)
            if (block) out += '\n'
        }
    }
    walk(range.cloneContents())
    return out.replace(/[\u00AD\u200B\u2060\uFEFF]/g, '').replace(/[^\S\n]+/g, ' ')
        .replace(/ ?\n[\s]*/g, '\n').trim()
}

const STOPS = new Set(['.', '!', '?', '…', '؟', '۔', '।', '。', '！', '？', '｡'])
const WIDE_STOPS = new Set(['。', '！', '？', '｡'])
const CLOSERS = new Set(['"', "'", '”', '’', '»', '›', ')', ']', '）', '」', '』', '】', '》', '〉'])
const OPENERS = new Set(['"', "'", '“', '‘', '«', '‹', '(', '[', '（', '「', '『', '【', '《', '¿', '¡'])
const ABBREVIATIONS = new Set(['mr', 'mrs', 'ms', 'dr', 'prof', 'st', 'jr', 'sr', 'vs', 'mt', 'capt',
    'col', 'gen', 'lt', 'sgt', 'rev', 'hon', 'fig', 'vol', 'no', 'pp', 'cf'])

/** Whether the stop marks at [mark, end) close a sentence, the next word
 * starting at [next]. The rules of the app's read aloud (sentences.dart). */
const closesSentence = (text, mark, end, next) => {
    while (next < text.length && OPENERS.has(text[next])) next++
    if (next >= text.length) return true
    const first = text[next]
    // "Really?" he said.
    if (first !== first.toUpperCase()) return false
    if (end - mark > 1 || text[mark] !== '.') return true
    const word = /\p{L}+$/u.exec(text.slice(Math.max(0, mark - 12), mark))?.[0] ?? ''
    const lower = word.toLowerCase()
    // No. 5, but "No. I won't."
    if (lower === 'no') return !/\d/.test(first)
    // An initial: J. R. R. Tolkien.
    return !ABBREVIATIONS.has(lower) && !(word.length === 1 && word !== lower)
}

/** Returns the sentence containing [range], at most 200 characters either
 * side of the words, for the lookup card, and the words' offset in it. */
const sentenceOf = range => {
    const word = selectionText(range)
    const { startContainer } = range
    const block = (startContainer.nodeType === 1 ? startContainer : startContainer.parentElement)
        ?.closest('p, li, dd, blockquote, h1, h2, h3, h4, h5, h6, div')
    if (!block) return { context: word, contextAt: 0 }
    const text = squash(plainText(block))
    // The offset of this selection, not of the word's first occurrence.
    const before = range.cloneRange()
    before.setStart(block, 0)
    before.setEnd(range.startContainer, range.startOffset)
    const picked = squash(rangeText(range))
    const at = squash(rangeText(before)).length + picked.length - picked.trimStart().length
    // A ruby reading picked on its own is in no sentence.
    if (!word.startsWith(text.slice(at, at + word.length))) return { context: word, contextAt: 0 }
    const from = Math.max(0, at - 200)
    const to = Math.min(text.length, at + word.length + 200)
    let start = from, end = to
    for (let i = from; i < to; i++) {
        if (!STOPS.has(text[i])) continue
        let stop = i + 1
        while (stop < text.length && STOPS.has(text[stop])) stop++
        let after = stop
        while (after < text.length && CLOSERS.has(text[after])) after++
        let next = after
        while (next < text.length && text[next] === ' ') next++
        const ends = next >= text.length || [...text.slice(i, stop)].some(c => WIDE_STOPS.has(c))
            || (next > after && closesSentence(text, i, stop, next))
        if (ends && i >= at + word.length) {
            end = after
            break
        }
        if (ends && next <= at) start = next
        i = after - 1
    }
    let sentence = text.slice(start, end)
    // A sentence cut short starts and ends with whole words.
    if (start === from && from > 0) {
        const whole = sentence.replace(/^\S*\s/, '')
        start += sentence.length - whole.length
        sentence = whole
    }
    if (end === to && to < text.length) sentence = sentence.replace(/\s\S*$/, '')
    const lead = sentence.length - sentence.trimStart().length
    return { context: sentence.trim(), contextAt: Math.max(0, at - start - lead) }
}

const showSelectionMenu = (doc, index, range) => {
    const l = options.labels
    const text = selectionText(range)
    const noted = inNote(doc)
    menuFor = { doc, index, range }
    menu.classList.remove('stack')
    menu.replaceChildren(...[
        button(l.copy, () => {
            post('copy', { text: copyText(range) })
            closeLookup()
            clearSelection(doc)
        }),
        // A passage is for translating, which is all its card does. An open
        // card needs no button, and punctuation has nothing to look up.
        hasWords(text) && !isLookedUp(doc, range)
            && button(isShort(text) ? l.lookup : l.translate, () => lookUp(doc, index, range)),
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
    const rects = [...range.getClientRects()]
        .filter(r => r.width || r.height).map(r => outerRect(doc, r))
    const [first, last] = [rects[0], rects.at(-1)]
    // Clear of iOS's selection handles, and of the card, which lies over the
    // other half of the screen.
    if (first) place([first, last], 24, !!lookup && options.lookupEdge !== 'bottom'
        && first.top + last.bottom > innerHeight)
    // The app's bars would cover it.
    post('menu')
}

const clearSelection = doc => {
    doc.getSelection()?.removeAllRanges()
    hideMenu()
    selectionCleared = performance.now()
}

const hideMenu = () => {
    menu.hidden = true
    menu.classList.remove('stack')
    menuFor = null
}

// ---------------------------------------------------------------------------
// Highlights, notes and place bookmarks
// ---------------------------------------------------------------------------

const newId = () => Array.from(crypto.getRandomValues(new Uint8Array(12)),
    b => (b % 36).toString(36)).join('')

/** Creates a highlight of [range] without drawing or saving it. */
const newHighlight = (index, range) => {
    const cfi = view.getCFI(index, range)
    const now = Date.now()
    return {
        id: newId(), kind: 'highlight', cfi: toStored(cfi, index, range), index,
        sectionId: sectionIdOf(index),
        text: squash(copyText(range)),
        color: options.highlightColor, underline: options.highlightUnderline,
        note: '', created: now, updated: now,
    }
}

/** Returns the existing highlight on exactly the same words as [a]. */
const sameHighlight = a => {
    const full = toFull(a.cfi, a.index)
    return [...annotations.values()].find(x => x.kind === 'highlight' && x.id !== a.id
        && toFull(x.cfi, x.index) === full)
}

const highlight = (doc, index, range) => {
    const a = newHighlight(index, range)
    // One highlight per range: show the existing one's menu.
    const there = sameHighlight(a)
    if (there) return there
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

/** Draws the highlights of section [index]: foliate keeps none for a section
 * that is not on screen, and each load makes a new overlay. */
const drawSection = index => {
    for (const [key, a] of annotations) {
        if (a.kind === 'highlight' && sectionOf(key) === index) view.addAnnotation({ value: key })
    }
}

const removeAnnotation = id => {
    for (const [key, a] of annotations) if (a.id === id) {
        annotations.delete(key)
        if (a.kind === 'highlight') view.deleteAnnotation({ value: key })
    }
}

/** [text] without whitespace and invisible characters. */
const bare = text => text.replace(/[\s\u00AD\u200B\u2060\uFEFF]/g, '')

/** Whether [range] holds [text], saved with or without ruby readings. */
const holds = (range, text) => {
    const want = bare(text)
    return bare(range.toString()) === want || bare(rangeText(range)) === want
}

/** Where [text] is in [doc], nearest to [range] or, without one, to the end;
 * null when nowhere. */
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

/** Moves a web highlight whose words are no longer at its stored place to
 * where they are now. Returns whether it did, or the words are nowhere. */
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

const onDrawAnnotation = e => {
    const { draw, annotation, doc, range } = e.detail
    if (annotation.search) return drawHit(draw, annotation.current)
    const a = annotations.get(annotation.value)
    if (!a) return
    if (kind === 'web' && a.kind === 'highlight' && a.text && !(range && holds(range, a.text))
        && moveHighlight(a, doc, range)) return
    if (!range) return
    const color = colors[a.color] ?? colors.yellow
    const mark = a.underline ? Overlayer.underline : Overlayer.highlight
    draw(a.note ? withNoteDot(mark) : mark,
        a.underline ? { color, width: 3, padding: 2 } : { color })
}

/** A search hit: an outline in the link colour, and for the hit the bar is
 * on, a fill and a heavier line. */
const drawHit = (draw, current) => {
    const color = options.theme.link
    if (!current) return draw(Overlayer.outline, { color, width: 2, padding: 2 })
    draw((rects, o) => {
        const g = document.createElementNS('http://www.w3.org/2000/svg', 'g')
        const fill = Overlayer.highlight(rects, o)
        fill.style.opacity = '.4'
        g.append(fill, Overlayer.outline(rects, { ...o, width: 3 }))
        return g
    }, { color, padding: 2 })
}

/** Draws [mark] with a dot after its last line, for a highlight with a note. */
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

const onShowAnnotation = ({ detail: { value, range, tap } }) => {
    const a = annotations.get(value)
    // At the edges the tap turns the page.
    if (!a || edgeAt(pagePoint(range.startContainer.ownerDocument, tap).x)) return
    lastTapOnAnnotation = performance.now()
    showAnnotationMenu(a, { range })
}

/** The range of [a]'s words, or null while its chapter is not loaded. */
const annotationRange = a => {
    const { index, anchor } = view.resolveCFI(toFull(a.cfi, a.index))
    const doc = view.renderer.getContents().find(c => c.index === index)?.doc
    return doc ? anchor(doc) : null
}

const showAnnotationMenu = (a, { range } = {}) => {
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
    const row = (...buttons) => {
        const div = document.createElement('div')
        div.className = 'row'
        div.append(...buttons)
        return div
    }
    const editNote = () => { hideMenu(); post('note', { annotation: a }) }
    menuFor = { annotation: a }
    menu.replaceChildren(
        // A preview of the note.
        ...(a.note ? [button(a.note, editNote, 'preview')] : []),
        row(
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
        row(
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
    let rects
    try {
        const r = range ?? annotationRange(a)
        const doc = r?.startContainer?.ownerDocument
        if (doc) rects = [...r.getClientRects()].filter(x => x.width).map(x => outerRect(doc, x))
    } catch {}
    if (!rects?.length) rects = [{ left: innerWidth / 2, right: innerWidth / 2, top: innerHeight / 2, bottom: innerHeight / 2 }]
    place([rects[0], rects.at(-1)])
}

/** Adds a bookmark to the current page, or removes the one it has. */
const toggleBookmark = () => {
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

/** Follows [href], then tells the app where [from] was, to go back to. */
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
// The note's view must be in the document to load, so it goes into the
// card, which is shown once the note has loaded.
footnotes.addEventListener('before-render', e => {
    const { view: nv } = e.detail
    closeNote()
    noteView = nv
    nv.addEventListener('load', ({ detail: { doc } }) => {
        markAlignment(doc)
        doc.addEventListener('selectionchange', () => onSelection(doc, null))
        doc.addEventListener('touchstart', () => { touchDownAt = performance.now() }, { passive: true })
        doc.addEventListener('touchend', () => { touchUpAt = performance.now() }, { passive: true })
        doc.addEventListener('contextmenu', e => e.preventDefault())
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
    nv.renderer.setStyles?.(bookStyles())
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
/** Whether [doc] is the open footnote's. */
const inNote = doc => !!doc && !!noteView?.renderer?.getContents?.().some(c => c.doc === doc)

const closeNote = () => {
    if (note.hidden) return
    if (lookup && inNote(lookup.doc)) closeLookup()
    note.hidden = true
    noteView?.close?.()
    note.querySelector('.body').replaceChildren()
    noteView = null
    post('footnote', { open: false })
}

// ---------------------------------------------------------------------------
// The line guide
// ---------------------------------------------------------------------------

// Only its grip takes touches: the words under the band can still be
// selected, and the page turned.
{
    const band = guide.querySelector('.band')
    const grip = guide.querySelector('.grip')
    let start = null
    const moveTo = top => {
        const min = options.insets.top
        const max = innerHeight - options.insets.bottom - band.offsetHeight
        guide.style.setProperty('--y', `${Math.min(Math.max(min, top), Math.max(min, max))}px`)
    }
    grip.addEventListener('pointerdown', e => {
        start = { y: e.clientY, top: band.getBoundingClientRect().top }
        grip.setPointerCapture(e.pointerId)
    })
    grip.addEventListener('pointermove', e => {
        if (start) moveTo(start.top + e.clientY - start.y)
    })
    grip.addEventListener('pointerup', () => { start = null })
    grip.addEventListener('pointercancel', () => { start = null })
    // A turned phone keeps the band on the screen.
    addEventListener('resize', () => {
        if (!guide.hidden) moveTo(band.getBoundingClientRect().top)
    })
}

// ---------------------------------------------------------------------------
// Search and read aloud
// ---------------------------------------------------------------------------

let searchStop = null
/** Searches the book for [query]. For a web novel only the loaded chapters
 * are searched, unless [all] is set. */
const search = async (query, all = false) => {
    searchStop?.abort()
    const stop = searchStop = new AbortController()
    view.clearSearch()
    if (!query?.trim()) return
    searchingLoaded = kind === 'web' && !all
    try {
        for await (const result of view.search({
            query, matchCase: false, matchDiacritics: false, matchWholeWords: false,
            signal: stop.signal,
        })) {
            if (stop.signal.aborted) return
            if (result === 'done') break
            if (result.progress != null) post('searchProgress', { progress: result.progress })
            if (result.subitems) post('searchResults', {
                query, index: result.index, label: result.label,
                items: result.subitems.map(({ cfi, excerpt }) => ({ cfi, excerpt })),
            })
        }
    } catch (e) {
        report('search', e)
    } finally {
        if (stop === searchStop) searchingLoaded = false
    }
    if (!stop.signal.aborted) post('searchDone', { query, all: kind !== 'web' || all })
}

// The section's text as the app's extractor sees it, to find a unit in it:
// every text node but those in script, style and template (CSS is not
// applied), the reader's own error placeholders and what is not spoken, with
// a space between blocks and whitespace collapsed.
const GAP_TAGS = new Set(['p', 'div', 'li', 'ul', 'ol', 'dl', 'dd', 'dt', 'blockquote', 'pre', 'br', 'hr',
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'table', 'tr', 'td', 'th', 'caption', 'section', 'article', 'aside',
    'nav', 'header', 'footer', 'main', 'figure', 'figcaption', 'address', 'details', 'summary', 'body'])
const SKIPPED_TAGS = new Set(['script', 'style', 'template', 'noscript'])
const UNSPOKEN_TAGS = new Set(['rt', 'rp', 'figcaption', 'figure', 'aside'])
const UNSPOKEN_TYPES = new Set(['noteref', 'backlink', 'pagebreak', 'footnote', 'footnotes', 'endnote',
    'endnotes', 'rearnote', 'sidebar'])
const UNSPOKEN_ROLES = new Set(['doc-noteref', 'doc-backlink', 'doc-pagebreak', 'doc-footnote',
    'doc-endnote', 'doc-endnotes'])
const OPS = 'http://www.idpf.org/2007/ops'

/** Whether read aloud skips [el] and what is in it; the app applies the same
 * list (section_text.dart). */
const unspoken = el => UNSPOKEN_TAGS.has(el.localName)
    || (el.getAttribute('epub:type') ?? el.getAttributeNS(OPS, 'type') ?? '')
        .split(/\s+/).some(w => UNSPOKEN_TYPES.has(w))
    || UNSPOKEN_ROLES.has(el.getAttribute('role'))
    || (el.localName === 'sup' && !!el.querySelector('a'))
const SPACE = /\s/
let textIndexBuilds = 0
const textIndexes = new WeakMap()

/** [doc]'s text: { text, nodes, nodeNo, nodeOf, offOf }, where character i
 * of the text came from nodes[nodeOf[i]] at offset offOf[i]. */
const textIndexOf = doc => {
    let index = textIndexes.get(doc)
    if (index) return index
    textIndexBuilds++
    const nodes = [], nodeNo = new Map(), nodeOf = [], offOf = []
    let text = '', gap = false, lastNo = 0, lastOff = 0
    const walk = parent => {
        for (const node of parent.childNodes) {
            if (node.nodeType === 3) {
                const data = node.data
                let no = -1
                for (let i = 0; i < data.length; i++) {
                    if (SPACE.test(data[i])) {
                        gap = true
                        continue
                    }
                    if (no < 0) {
                        no = nodes.length
                        nodes.push(node)
                        nodeNo.set(node, no)
                    }
                    if (gap && text) {
                        text += ' '
                        nodeOf.push(lastNo)
                        offOf.push(lastOff)
                    }
                    gap = false
                    text += data[i]
                    nodeOf.push(lastNo = no)
                    offOf.push(lastOff = i)
                }
            } else if (node.nodeType === 1) {
                const name = node.localName
                if (SKIPPED_TAGS.has(name) || node.classList.contains('mg-error') || unspoken(node)) continue
                const block = GAP_TAGS.has(name)
                if (block) gap = true
                walk(node)
                if (block) gap = true
            }
        }
    }
    if (doc.body) walk(doc.body)
    index = { text, nodes, nodeNo, nodeOf, offOf }
    textIndexes.set(doc, index)
    return index
}

/** The offset in [index]'s text of the first character at or after the
 * boundary point ([container], [offset]). */
const textOffsetAt = (index, container, offset) => {
    let node = container, off = offset
    if (container.nodeType !== 3) {
        node = container.childNodes[offset]
        if (!node) {
            node = container
            while (node && !node.nextSibling) node = node.parentNode
            node = node?.nextSibling
        }
        off = 0
        const walker = container.ownerDocument.createTreeWalker(container.ownerDocument.body)
        walker.currentNode = node ?? container
        while (node && !index.nodeNo.has(node)) node = walker.nextNode()
    } else if (!index.nodeNo.has(node)) {
        return textOffsetAt(index, node.parentNode, [...node.parentNode.childNodes].indexOf(node) + 1)
    }
    if (!node) return index.text.length
    const no = index.nodeNo.get(node)
    let lo = 0, hi = index.text.length
    while (lo < hi) {
        const mid = (lo + hi) >> 1
        const before = index.nodeOf[mid] < no || (index.nodeOf[mid] === no && index.offOf[mid] < off)
        if (before) lo = mid + 1
        else hi = mid
    }
    return lo
}

/** The range over [from, to) of [index]'s text. */
const textRange = (doc, index, from, to) => {
    const range = doc.createRange()
    range.setStart(index.nodes[index.nodeOf[from]], index.offOf[from])
    range.setEnd(index.nodes[index.nodeOf[to - 1]], index.offOf[to - 1] + 1)
    return range
}

/** What the app needs to find the text from the boundary point
 * ([container], [offset]) of [doc]: up to 100 characters before it and 200
 * from it. */
const textFrom = (doc, container, offset) => {
    const found = textIndexOf(doc)
    const { text } = found
    let at = textOffsetAt(found, container, offset)
    while (text[at] === ' ') at++
    return { before: text.slice(Math.max(0, at - 100), at), after: text.slice(at, at + 200) }
}

const TTS_MARK = 'mg-tts'
const TTS_WORD = 'mg-tts-word'
/** Where the voice is, as the app said last: ttsMark's arguments. */
let ttsAt = null
/** The unit marked: { doc, overlayer, at, from, theme, word }. */
let ttsUnit = null
/** The first spoken word, or the unit's first character, where last marked. */
let ttsAim = null
/** The reader turned the page away from the voice, which then goes on without
 * it, until its place is on the screen again or the app calls ttsFollow. */
let ttsAway = false
/** The page is being moved to the voice. */
let ttsMoving = false
/** The unit that was not on the page even after going there: not looked for
 * again at its every word. */
let ttsLost = null

/** The word as a stronger mark: the link colour, nearly solid, multiplied
 * into dark text on a light page and screened into light text on a dark one. */
const drawWord = (rects, o) => {
    const g = Overlayer.highlight(rects, o)
    g.style.opacity = '.55'
    g.style.mixBlendMode = options.theme.dark ? 'screen' : 'multiply'
    return g
}

/** Whether some of [range], a word that may be hyphenated across two pages, is
 * on the screen, or it has no box to place. A fixed-layout book keeps pages
 * ready, hidden, that are not. */
const onScreen = (doc, range) => {
    if (!frameOf(doc)?.getClientRects().length
        || !view.renderer.getContents().some(c => c.doc === doc)) return false
    const rects = [...range.getClientRects()].filter(r => r.width || r.height)
    return !rects.length || rects.some(rect => {
        const r = outerRect(doc, rect)
        const x = (r.left + r.right) / 2, y = (r.top + r.bottom) / 2
        return x >= 0 && x < innerWidth && y >= options.insets.top && y < innerHeight - options.insets.bottom
    })
}

const aimShown = () => !!ttsAim && onScreen(ttsAim.startContainer.ownerDocument, ttsAim)

const setAway = away => {
    if (away === ttsAway) return
    ttsAway = away
    post('ttsAway', { away })
}

/** Whether the page may move with the voice: not while the reader is moving it,
 * or picking or looking up words on it. */
const mayFollow = () => !ttsAway && !ttsMoving && performance.now() - movedAt > 800
    && !lookup && menu.hidden && note.hidden

/** Where the unit [text] is in the text [found] of a document: { from, sure },
 * or null. It is [start] characters into its section, unless the document
 * holds only a chunk of a long one; [before], the text it follows, then tells
 * it from the same words elsewhere. */
const findUnit = (found, [, text, start, before]) => {
    const all = found.text
    if (all.startsWith(before + text, start - before.length)) return { from: start, shared: Infinity, sure: true }
    let best = null
    for (let at = all.indexOf(text); at >= 0; at = all.indexOf(text, at + 1)) {
        let shared = 0
        while (shared < before.length && shared < at
            && all[at - 1 - shared] === before[before.length - 1 - shared]) shared++
        if (!best || shared > best.shared
            || (shared === best.shared && Math.abs(at - start) < Math.abs(best.from - start)))
            best = { from: at, shared, sure: shared >= Math.min(20, before.length, at) }
    }
    return best
}

const isChunk = doc => !!doc.querySelector(`[${CHUNK_ATTRIBUTE}]`)

/** The start of the unit [at] as an anchor to go to, which is null in a
 * document that does not have it. */
const anchorOf = at => doc => {
    const found = textIndexOf(doc)
    const there = findUnit(found, at)
    return there && (there.sure || !isChunk(doc))
        ? textRange(doc, found, there.from, there.from + 1) : null
}
const sameUnit = (a, b) => [0, 1, 2].every(i => a?.[i] === b?.[i])

/** The unit in the documents on the page: { doc, overlayer, from }, or null. */
const unitOnPage = at => {
    let best = null
    for (const { index, doc, overlayer } of view.renderer.getContents()) {
        if (index !== at[0] || !overlayer) continue
        const here = findUnit(textIndexOf(doc), at)
        if (here && (here.sure || !isChunk(doc)) && !(best?.shared >= here.shared))
            best = { doc, overlayer, ...here }
    }
    return best
}

const eraseVoice = () => {
    ttsUnit = null
    for (const { overlayer } of view?.renderer?.getContents() ?? []) {
        overlayer?.remove(TTS_MARK)
        overlayer?.remove(TTS_WORD)
    }
}

/** Moves the page with [move], then marks the voice there, or goes after it
 * when it went on to another unit meanwhile. */
const moveToVoice = async move => {
    const at = ttsAt
    ttsMoving = true
    try {
        await move()
        // The move's own scroll event comes with the next frame.
        await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))
    } catch (e) {
        report('read aloud', e)
    }
    ttsMoving = false
    if (ttsAt) showVoice(sameUnit(ttsAt, at))
}

/** Marks the unit and the word at [ttsAt] and brings them into view, unless
 * the page was already [moved] there: the page with the word when paged, and
 * when scrolled only once it is off the screen. False when the unit is not on
 * the page, whose section, or chunk of it, is then opened. */
const showVoice = (moved = false) => {
    // Not before the book is open: the page may have been loaded again.
    if (!view?.renderer) return false
    const at = ttsAt
    const [index, text, , , wordStart, wordEnd] = at
    const theme = `${options.theme.link}${options.theme.dark}`
    let u = ttsUnit
    if (!(u && u.theme === theme && sameUnit(u.at, at)
        && view.renderer.getContents().some(c => c.doc === u.doc && c.overlayer === u.overlayer))) {
        eraseVoice()
        const here = text ? unitOnPage(at) : null
        if (!here) {
            const loaded = view.renderer.getContents().filter(c => c.index === index)
            if (moved) ttsLost = at
            else if (text && !sameUnit(ttsLost, at) && mayFollow()
                && (!loaded.length || loaded.some(c => isChunk(c.doc)))) {
                const place = anchorOf(at)
                moveToVoice(async () => {
                    // In another chunk, unless the section has no such text.
                    if (loaded.length && !place(await view.book.sections[index].createDocument())) return
                    await view.renderer.goTo({ index, anchor: place })
                })
            }
            return false
        }
        try {
            here.overlayer.add(TTS_MARK, textRange(here.doc, textIndexOf(here.doc), here.from, here.from + text.length),
                Overlayer.highlight, { color: options.theme.link })
        } catch (e) {
            report('read aloud', e)
            return false
        }
        u = ttsUnit = { ...here, at, theme, word: null }
    }
    const { doc, overlayer, from } = u
    const found = textIndexOf(doc)
    const end = Math.min(wordEnd, text.length)
    const word = wordStart >= 0 && end > wordStart
        ? textRange(doc, found, from + wordStart, from + end) : null
    const key = word && `${wordStart}:${end}`
    if (key !== u.word) {
        u.word = key
        overlayer.remove(TTS_WORD)
        if (word) overlayer.add(TTS_WORD, word, drawWord, { color: options.theme.link })
    }
    ttsAim = word ?? textRange(doc, found, from, from + 1)
    if (onScreen(doc, ttsAim)) setAway(false)
    else if (!moved && mayFollow()) {
        const aim = ttsAim
        moveToVoice(async () => {
            const r = view.renderer
            // Scrolled to in a section preloaded beside the page's own, the
            // place would still be reported as in that one.
            const own = r.getContents().find(c => c.index === r.primaryIndex)?.doc === doc
            if (own) await r.scrollToAnchor?.(aim, false)
            else await r.goTo({ index, anchor: aim })
            // Scrolled, with some lines before it, clear of the faded edge. The
            // end of the book or chapter has them already.
            if (r.scrolled && r.scrollProp === 'scrollTop') {
                const above = outerRect(doc, aim.getBoundingClientRect()).top - options.insets.top
                r.containerPosition -= Math.max(0, innerHeight * 0.15 - above)
            }
        })
    }
    return true
}

/** Marks the voice at the unit [text], which is [start] characters into
 * section [index] after the text [before], and at [wordStart, wordEnd) in it
 * when given; see showVoice. */
const ttsMark = (index, text, start = 0, before = '', wordStart = -1, wordEnd = -1) => {
    ttsAt = [index, text, start, before, wordStart, wordEnd]
    return showVoice()
}
/** Keeps the page where it is while the voice goes on elsewhere, as when the
 * reader turned it away. */
const ttsLeave = () => setAway(true)
/** Brings the page back to the voice, to go along with it again. */
const ttsFollow = () => {
    setAway(false)
    movedAt = -Infinity
    ttsLost = null
    return !!ttsAt && showVoice()
}
const ttsClear = () => {
    ttsAt = ttsAim = ttsLost = null
    ttsMoving = false
    setAway(false)
    eraseVoice()
}
/** The start of what is on the screen, to read aloud from. */
const textAt = () => {
    const range = view.lastLocation?.range
    const doc = range?.startContainer.ownerDocument
    const content = view.renderer.getContents().find(c => c.doc === doc)
    if (!content) return { index: -1, before: '', after: '' }
    return { index: content.index, ...textFrom(doc, range.startContainer, range.startOffset) }
}

// ---------------------------------------------------------------------------
// What the app calls
// ---------------------------------------------------------------------------

globalThis.reader = {
    open,
    setOptions,
    next, prev, turnNow,
    goTo: target => view.goTo(target, { focus: true }),
    goToStored: async (cfi, index, id) => {
        await view.goTo(toFull(cfi, index), { focus: true })
        // Where a highlight at the edge, which no tap opens, has its menu.
        const a = [...annotations.values()].find(a => a.id === id && a.kind === 'highlight')
        if (a) showAnnotationMenu(a)
    },
    goToFraction: f => view.goToFraction(Math.min(Math.max(f, 0), 1)),
    // A print page by its label, or else the nth location.
    goToPage: label => {
        const want = String(label).trim().toLowerCase()
        const item = (view.book.pageList ?? []).find(p => String(p.label).trim().toLowerCase() === want)
        if (item) return view.goTo(item.href)
        const n = Number(want), total = kind === 'web' ? 0 : view.lastLocation?.location?.total
        if (n > 0 && total) return view.goToFraction(Math.min((n - 1) / total, 1))
    },
    search,
    showHit: cfi => view.showHit(cfi),
    clearSearch: () => {
        searchStop?.abort()
        view.clearSearch()
    },
    // The app changing a bookmark (Contents, Undo) changes this page's ribbon.
    addAnnotation: a => {
        addAnnotation(a)
        if (a.kind === 'bookmark' && view.lastLocation) sendRelocate(view.lastLocation)
    },
    removeAnnotation: id => {
        const kind = [...annotations.values()].find(a => a.id === id)?.kind
        removeAnnotation(id)
        if (kind === 'bookmark' && view.lastLocation) sendRelocate(view.lastLocation)
    },
    toggleBookmark,
    details,
    ttsMark, ttsLeave, ttsFollow, ttsClear, textAt,
    // For the page tests: how many times a section's text has been indexed.
    ttsStats: () => ({ indexes: textIndexBuilds }),
    // A section's HTML, to read aloud books the app can't unzip.
    // Empty for a section with no text or a damaged one.
    sectionHtml: async index => {
        try {
            const doc = await view.book.sections[index]?.createDocument?.()
            return doc ? new XMLSerializer().serializeToString(doc) : ''
        } catch {
            return ''
        }
    },
    hideMenu: () => { hideMenu(); closeNote() },
    // Called when the app closes its lookup card.
    endLookup,
    // Reloads the failed web chapters on screen, when the app comes back from
    // the source's page or another app, or the connection does.
    retry: () => Promise.all((view?.renderer?.getContents() ?? [])
        .filter(c => c.doc.querySelector('.mg-error'))
        .map(c => refill(c.doc, c.index))),
}
for (const [name, fn] of Object.entries(globalThis.reader)) {
    globalThis.reader[name] = (...args) => {
        lastActivity = name
        return fn(...args)
    }
}

bindTouches(bookEl, document)
addEventListener('online', () => globalThis.reader.retry())

await platformReady
post('ready', {})
if (!inApp && params.get('book')) {
    const opts = params.get('options')
    open({ url: params.get('book'), textStart: true, options: opts ? JSON.parse(opts) : {} })
}
