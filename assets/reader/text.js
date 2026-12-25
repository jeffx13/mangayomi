import { view } from './state.js'

const CJK = /[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]/u

/** Chinese and Japanese have no spaces: a run is a word up to a length. */
export const isWord = text => /^[\p{L}\p{M}\p{N}'’-]+$/u.test(text)
    && (CJK.test(text) ? [...text].length <= 8 : text.length <= 24)

/** Punctuation alone has nothing to look up or translate. */
export const hasWords = text => /[\p{L}\p{N}]/u.test(text)

/** As the app decides. */
export const isShort = text => CJK.test(text)
    ? [...text].length <= 8
    : text.length <= 60 && text.split(/\s+/).length <= 3

export const langOf = doc => doc.documentElement.lang || view.language?.canonical || ''

export const wordsIn = text => {
    if (!CJK.test(text) || !isShort(text) || !Intl.Segmenter) return []
    return [...new Intl.Segmenter('zh', { granularity: 'word' }).segment(text)]
        .filter(s => s.isWordLike && s.segment.length > 1).map(s => s.segment)
}

export const squash = text => text.replace(/[\u00AD\u200B\u2060\uFEFF]/g, '').replace(/\s+/g, ' ')

export const plainText = node => {
    const copy = node.cloneNode(true)
    copy.querySelectorAll('rt, rp').forEach(e => e.remove())
    return copy.textContent
}

export const rangeText = range => plainText(range.cloneContents())

export const selectionText = range => squash(rangeText(range)).trim()

const BLOCKS = new Set(['P', 'DIV', 'LI', 'DD', 'DT', 'BLOCKQUOTE', 'PRE', 'TR', 'H1', 'H2', 'H3', 'H4', 'H5', 'H6'])

export const copyText = range => {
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

/** The rules of the app's read aloud (sentences.dart). */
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

/** At most 1200 characters of whole words around [at] to [end]. */
const around = (text, at, end) => {
    const most = 1200
    if (text.length <= most) return text.trim()
    const from = Math.max(0, Math.min(at - Math.floor((most - (end - at)) / 2), text.length - most))
    let part = text.slice(from, from + most)
    if (from > 0 && /\S/.test(text[from - 1])) part = part.replace(/^\S*\s/, '')
    if (from + most < text.length && /\S/.test(text[from + most])) part = part.replace(/\s\S*$/, '')
    return part.trim()
}

/** At most 200 characters either side of the words. */
export const sentenceOf = range => {
    const word = selectionText(range)
    const { startContainer } = range
    const block = (startContainer.nodeType === 1 ? startContainer : startContainer.parentElement)
        ?.closest('p, li, dd, blockquote, h1, h2, h3, h4, h5, h6, div')
    if (!block) return { context: word, contextAt: 0, paragraph: word }
    const text = squash(plainText(block))
    // The offset of this selection, not of the word's first occurrence.
    const before = range.cloneRange()
    before.setStart(block, 0)
    before.setEnd(range.startContainer, range.startOffset)
    const picked = squash(rangeText(range))
    const at = squash(rangeText(before)).length + picked.length - picked.trimStart().length
    // A ruby reading picked on its own is in no sentence.
    if (!word.startsWith(text.slice(at, at + word.length))) return { context: word, contextAt: 0, paragraph: word }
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
    return {
        context: sentence.trim(),
        contextAt: Math.max(0, at - start - lead),
        paragraph: around(text, at, at + word.length),
    }
}
