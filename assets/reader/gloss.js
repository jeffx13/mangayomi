// Short meanings above the words past one's level, drawn over the page, so that
// the book's text stays as it is.
import { post, report } from './app.js'
import { frameOf } from './dom.js'
import { options, view } from './state.js'
import { isChinese } from './styles.js'
import { changed } from './turns.js'
import { isVertical } from './vertical.js'

const KEY = 'mg-gloss'
// Meanings are of English words, set over Latin lines.
const LEFT_OUT = 'h1, h2, h3, h4, h5, h6, sup, rt, rp, pre, code, script, style, .mg-error'
const WORD = /\p{L}+(?:['’\-]\p{L}+)*/gu
const LATIN = /^[A-Za-z'’\-]+$/
const DETERMINERS = new Set(('a an the this that these those my your his her its our their '
    + 'some any no every each').split(' '))
const BEFORE_VERBS = new Set(('to i you we they he she it will would can could shall should may '
    + 'might must not don’t didn’t don\'t didn\'t').split(' '))
const BEFORE_ADJECTIVES = new Set('very so too quite rather more most'.split(' '))

/** A meaning for each word and kind the app was asked about; '' for none. */
const known = new Map()
/** A section's words that have one, by its overlayer. */
const drawn = new WeakMap()
let level = 0
let timer, asking = false

export const glossesWanted = () => options.gloss > 0 && !isChinese()
    && /^(en|und|mul|all)?(-|$)/i.test(view?.language?.canonical ?? '')

const clear = () => {
    for (const { overlayer } of view?.renderer?.getContents() ?? []) {
        if (!drawn.get(overlayer)?.words.length) continue
        overlayer.remove(KEY)
        drawn.delete(overlayer)
        changed('page')
    }
}

/** The options changed, or the app has its dictionary now. */
export const glossAgain = () => {
    level = options.gloss
    known.clear()
    clear()
    glossMoved()
}

export const glossSet = () => { if (options.gloss !== level) glossAgain() }

/** Soon after the page moved, so the turn itself stays as quick. */
export const glossMoved = () => {
    clearTimeout(timer)
    if (glossesWanted()) timer = setTimeout(run, 60)
}

const kindOf = before => DETERMINERS.has(before) ? 'n'
    : BEFORE_VERBS.has(before) ? 'v' : BEFORE_ADJECTIVES.has(before) ? 'a' : ''

/** The words on this screen and as much again after it. */
const wordsInSight = (doc, range) => {
    const out = []
    const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT, {
        acceptNode: node => node.parentElement.closest(LEFT_OUT)
            ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT,
    })
    let left = Math.max(range.toString().length, 600) * 2
    let before = '.'
    for (let node; left > 0 && (node = walker.nextNode());) {
        if (range.comparePoint(node, node.length) < 0) continue
        left -= node.length
        let end = 0
        for (const found of node.data.matchAll(WORD)) {
            const [word] = found
            // A full stop between them starts a sentence anew.
            const between = node.data.slice(end, found.index)
            if (/[.!?]/.test(between)) before = '.'
            end = found.index + word.length
            if (word.length > 2 && LATIN.test(word)) {
                const kind = /ly$/.test(word) ? 'ad' : kindOf(before)
                out.push({
                    node, start: found.index, end,
                    key: `${word}|${kind}|${before === '.' ? 1 : 0}`,
                    word, kind, first: before === '.',
                })
            }
            before = word.toLowerCase()
        }
        const rest = node.data.slice(end)
        if (/[.!?]["'”’)\]]*\s*$/.test(rest)) before = '.'
    }
    return out
}

const draw = (rects, { words, doc }) => {
    const svg = 'http://www.w3.org/2000/svg'
    const g = document.createElementNS(svg, 'g')
    const at = []
    for (const { node, start, end, meaning } of words) {
        const range = doc.createRange()
        range.setStart(node, start)
        range.setEnd(node, end)
        const rect = range.getClientRects()[0]
        if (!rect?.width) continue
        const size = Math.round(parseFloat(
            doc.defaultView.getComputedStyle(node.parentElement).fontSize) * 0.58)
        at.push({ x: rect.left + rect.width / 2, y: rect.top, size, meaning })
    }
    at.sort((a, b) => a.y - b.y || a.x - b.x)
    for (const [i, w] of at.entries()) {
        const text = document.createElementNS(svg, 'text')
        text.textContent = w.meaning
        text.setAttribute('x', w.x)
        text.setAttribute('y', w.y - w.size / 8)
        text.setAttribute('text-anchor', 'middle')
        text.setAttribute('font-size', w.size)
        text.setAttribute('font-family',
            '-apple-system, "PingFang SC", "Noto Sans CJK SC", "Microsoft YaHei", sans-serif')
        text.setAttribute('fill', options.theme.link)
        // Room up to the next word's meaning on the line; a wider one is pressed together.
        const near = [at[i - 1], at[i + 1]].filter(o => o && Math.abs(o.y - w.y) < w.size)
        const room = Math.min(...near.map(o => Math.abs(o.x - w.x)
            - o.meaning.length * o.size / 2 - 2), Infinity) * 2
        const width = w.meaning.length * w.size
        if (width > room) {
            text.setAttribute('textLength', Math.max(room, width / 2))
            text.setAttribute('lengthAdjust', 'spacingAndGlyphs')
        }
        g.append(text)
    }
    return g
}

const run = async () => {
    const range = view?.lastLocation?.range
    const doc = range?.startContainer.ownerDocument
    if (!doc?.body || asking || !glossesWanted() || isVertical(doc)) return
    const content = view.renderer.getContents().find(c => c.doc === doc)
    if (!content?.overlayer || !frameOf(doc)) return
    const words = wordsInSight(doc, range)
    const unknown = new Map(words.filter(w => !known.has(w.key))
        .map(w => [w.key, { key: w.key, word: w.word, kind: w.kind, first: w.first }]))
    if (unknown.size) {
        asking = true
        const asked = level
        let answer
        try {
            answer = await post('gloss', { words: [...unknown.values()] })
        } catch (e) {
            report('gloss', e)
        }
        asking = false
        if (asked !== level) return run()
        if (!answer || answer.missing) return
        for (const key of unknown.keys()) known.set(key, answer[key] ?? '')
        // Turned on meanwhile.
        if (view?.lastLocation?.range !== range) return run()
    }
    mark(content, words)
}

const mark = ({ doc, overlayer }, words) => {
    let have = drawn.get(overlayer)
    if (!have) drawn.set(overlayer, have = { words: [], seen: new Map() })
    let added = false
    for (const w of words) {
        const meaning = known.get(w.key)
        if (!meaning) continue
        const seen = have.seen.get(w.node) ?? new Set()
        if (seen.has(w.start)) continue
        have.seen.set(w.node, seen.add(w.start))
        have.words.push({ node: w.node, start: w.start, end: w.end, meaning })
        added = true
    }
    if (!added) return
    // Drawn anew with all of them: the overlayer draws it again with each new layout.
    const range = doc.createRange()
    range.selectNodeContents(doc.body)
    range.collapse(true)
    overlayer.add(KEY, range, draw, { words: have.words, doc })
    changed('page')
}
