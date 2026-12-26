import { glossesWanted } from './gloss.js'
import { kind, options, view } from './state.js'
import { changed } from './turns.js'
import { isVertical, setsVertical } from './vertical.js'

const fontsBase = new URL('fonts/', import.meta.url).href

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
    const own = ownFont()
    if (own) faces.push(`@font-face { font-family: "mg-own"; font-display: block;
        src: url("${fontsBase}own/${encodeURIComponent(own)}"); }`)
    if (isChinese()) for (const [id, names] of Object.entries(chineseFaces)) {
        const file = `url("${fontsBase}${id}")`
        faces.push(`@font-face { font-family: "mg-${id}"; font-display: block; src: ${file}; }`)
        for (const name of names) faces.push(`@font-face { font-family: "${name}";
            font-display: block; src: local("${name}"), ${file}; }`)
    }
    return faces.join('\n')
}

/** Ids as chineseFonts in book_fonts.dart; an iPhone has neither face. */
const chineseFaces = {
    song: ['宋体', 'SimSun', 'STSong', 'Songti SC', '华文宋体'],
    kai: ['楷体', 'KaiTi', '楷体_GB2312', 'KaiTi_GB2312', 'STKaiti', 'Kaiti SC', '华文楷体'],
}

/** The file of the font a person added, when it is the one chosen. */
const ownFont = () => {
    const chosen = isChinese() ? options.fontZh : options.font
    return chosen.startsWith('own:') ? chosen.slice(4) : ''
}

const chosenFont = () => {
    const { font, fontZh } = options
    if (ownFont()) return '"mg-own", serif'
    if (!isChinese()) return font === 'original' ? '' : font
    if (fontZh === 'heiti') return '-apple-system, "PingFang SC", "Microsoft YaHei", sans-serif'
    return fontZh in chineseFaces ? `"mg-${fontZh}", serif` : ''
}

const isCJK = lang => /^(zh|ja|ko)\b/i.test(lang ?? '')

/** Books often say English when they are Chinese. */
export const isChinese = () => {
    const lang = view?.language?.canonical ?? ''
    const title = JSON.stringify(view?.book?.metadata?.title ?? '')
    return /^zh\b/i.test(lang) || !isCJK(lang) && /\p{Script=Han}/u.test(title)
        && !/[\p{Script=Hiragana}\p{Script=Katakana}]/u.test(title)
}

// A book's font may lack a translation's characters or forms.
const TRANSLATION_FONTS = {
    'zh-Hans': '"PingFang SC", "Noto Sans CJK SC", "Microsoft YaHei"',
    'zh-Hant': '"PingFang TC", "Noto Sans CJK TC", "Microsoft JhengHei"',
    ja: '"Hiragino Sans", "Noto Sans CJK JP", "Yu Gothic"',
    ko: '"Apple SD Gothic Neo", "Noto Sans CJK KR", "Malgun Gothic"',
}

const translationFont = lang => TRANSLATION_FONTS[lang]
    ? `font-family: ${TRANSLATION_FONTS[lang]}, sans-serif !important;` : ''

export const bookStyles = ({ down = setsVertical() } = {}) => {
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
        /* a failed chapter's Retry and Update are buttons, not links */
        a:any-link[href^="#mg-retry-"], a:any-link[href="#mg-update"] {
            display: inline-block; padding: .4em 1em; border-radius: 10px;
            background: color-mix(in srgb, ${t.fg} 10%, transparent) !important;
            color: ${t.fg} !important; font-weight: 600 !important;
            text-decoration: none !important; text-indent: 0 !important; }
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
        body [data-mg-tr]::after {
            content: attr(data-mg-tr) !important;
            display: block !important;
            white-space: pre-line;
            unicode-bidi: plaintext;
            text-align: start;
            text-indent: 0;
            margin-block-start: .3em;
            font-size: .85em;
            font-style: normal;
            font-weight: normal;
            font-variant: normal;
            line-height: 1.5;
            letter-spacing: normal;
            word-spacing: normal;
            text-transform: none;
            text-decoration: none;
            /* quieter in the paragraph's own color, a dark box's too */
            opacity: .72;
            ${translationFont(o.translate?.lang)}
        }
        ${isChinese() ? 'body { text-autospace: normal; }' : ''}
        body[data-mg-picture] { display: grid !important; align-content: center;
            min-height: 99%; }
        ${o.horizontal ? 'body, body * { writing-mode: horizontal-tb !important; }' : ''}
        ${down ? `html, body, body * { -webkit-writing-mode: vertical-rl !important;
            writing-mode: vertical-rl !important; }` : ''}
        mg-tcy { -webkit-text-combine: horizontal; text-combine-upright: all; }
        ${plain ? `html, body, body :not(code, pre, kbd, samp, code *, pre *)
            { font-family: Georgia, "Iowan Old Style", "Times New Roman", serif !important; }
            body ${text} { line-height: 1.55 !important; }
            body ${block} { text-indent: 0 !important; }` : ''}
        ${chosenFont() ? `html, body, body :not(code, pre, kbd, samp, code *, pre *)
            { font-family: ${chosenFont()} !important; }` : ''}
        ${o.lineHeight > 0 ? `body ${text} { line-height: ${o.lineHeight} !important; }` : ''}
        ${glossesWanted() && !down ? `body :where(p, li, dd, blockquote, div)
            { line-height: ${Math.max(o.lineHeight, 2.1)} !important; }` : ''}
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
            margin-block: 0 !important; }
            ${isCJK(lang) ? '' : `body :is(h1, h2, h3, h4, h5, h6, hr, blockquote, figure, div:not(:has(p))) + p,
            body p:first-child { text-indent: 0 !important; }`}
            ${plain ? '' : 'body [data-mg-align="center"] { text-indent: 0 !important; }'}` : ''}
        ${o.paragraphs === 'spaced' ? `body p { text-indent: 0 !important;
            margin-block: 0 .9em !important; }` : ''}
        img, svg, video { max-width: 100%; }
        /* what would run out of the column is cut off there, or lies on the next page */
        body pre { white-space: pre-wrap !important; overflow-wrap: anywhere !important; }
        body table { max-width: 100% !important; }
        body :where(td, th) { white-space: normal !important; overflow-wrap: anywhere; }
        ::selection { background: color-mix(in srgb, ${'#0a84ff'} 35%, transparent); }
        ${o.locked ? 'html, body, body * { -webkit-user-select: none !important; user-select: none !important; }' : ''}`
    return [before, after]
}

/** NaN when it is mostly clear. */
const lightness = color => {
    const [r, g, b, a = 1] = color.match(/[\d.]+/g)?.map(Number) ?? []
    return a >= 0.5 ? 0.299 * r + 0.587 * g + 0.114 * b : NaN
}

const textLightness = el => {
    const texts = el.ownerDocument.createTreeWalker(el, NodeFilter.SHOW_TEXT)
    let node
    while ((node = texts.nextNode()) && !node.data.trim());
    return node ? lightness(el.ownerDocument.defaultView.getComputedStyle(node.parentElement).color) : NaN
}

/** Whether the book is written down the page by its own styles. */
export let wroteDown = false

export const forgetWroteDown = () => { wroteDown = false }

/** A picture behind the text can't be told, so the text's own colour decides. */
export const markAlignment = doc => {
    const ours = [...doc.querySelectorAll('style')]
        .filter(s => s.textContent.startsWith('/* mangayomi */'))
    for (const s of ours) s.media = 'not all'
    try {
        if (isVertical(doc)) wroteDown = true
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
    if (pictures.length === 1 && !doc.body.textContent.trim())
        doc.body.setAttribute('data-mg-picture', '')
    else if (!view?.isFixedLayout) void markInk(pictures.filter(p => p.localName === 'img'))
}

/** Decoded one at a time, so a chapter full of drawings opens as fast. */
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
        // Not a photo or a shaded face, which nobody wants as a negative.
        if (white >= 0.75 && white + black >= 0.85 && black > 0.003)
            img.setAttribute('data-mg-ink', 'drawing')
    }
    if (imgs.some(img => img.hasAttribute('data-mg-ink'))) changed('page')
}

/** Null when it has color or can't be read (not loaded, or another site's). */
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
