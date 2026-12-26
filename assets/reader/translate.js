// Drawn from an attribute, so the book's text stays as it is.

const PARAGRAPHS = 'p, li, dd, dt, blockquote, figcaption, div'
// One holding any of these is not itself a paragraph.
const BLOCKS = `${PARAGRAPHS}, ul, ol, dl, table, figure, section, article, aside, header, footer, nav, pre, h1, h2, h3, h4, h5, h6`
const LEFT_OUT = 'nav, pre, code, table, h1, h2, h3, h4, h5, h6'
export const ATTRIBUTE = 'data-mg-tr'

/** Verse and other broken lines go one by one. */
const linesOf = el => {
    const copy = el.cloneNode(true)
    copy.querySelectorAll('rt, rp').forEach(e => e.remove())
    copy.querySelectorAll('br').forEach(e => e.replaceWith('\u0001'))
    return copy.textContent.replace(/[\u00AD\u200B\u2060\uFEFF]/g, '').split('\u0001')
        .map(line => line.replace(/\s+/g, ' ').trim())
        .filter(line => /\p{L}/u.test(line))
}

const endsBefore = (el, range) => {
    const whole = el.ownerDocument.createRange()
    whole.selectNodeContents(el)
    return whole.compareBoundaryPoints(Range.START_TO_END, range) <= 0
}

const before = (a, b) => a.doc.defaultView.frameElement
    .compareDocumentPosition(b.doc.defaultView.frameElement) & Node.DOCUMENT_POSITION_FOLLOWING

export class Translations {
    #host
    #config = null // { lang, by, ahead }
    #known = new Map() // a line's translation, '' for one to leave alone
    #failed = new Set()
    #asked = new WeakSet() // documents whose saved translations were asked for
    #found = new WeakMap() // a document's paragraphs
    #fetching = false
    #reading = 0 // requests for the saved ones under way
    #timer
    #screen

    constructor(host) {
        this.#host = host
    }

    get on() {
        return !!this.#config
    }

    reset() {
        clearTimeout(this.#timer)
        this.#config = null
        this.#forget()
    }

    set(config) {
        const was = this.#config
        if (JSON.stringify(config) === JSON.stringify(was)) return
        this.#config = config
        const other = was?.lang !== config?.lang || was?.by !== config?.by
        if (other) this.#forget()
        if (was && other) this.#redraw()
        if (config) this.schedule()
    }

    #forget() {
        this.#known.clear()
        this.#failed.clear()
        this.#asked = new WeakSet()
    }

    /** Not laid out yet, so what is known goes in now. */
    load(doc) {
        if (!this.#config) return
        for (const { el, lines } of this.#paragraphs(doc)) {
            const text = this.#textFor(lines)
            if (text) el.setAttribute(ATTRIBUTE, text)
        }
    }

    refilled(doc) {
        this.#found.delete(doc)
        this.#asked.delete(doc)
        if (this.#config) this.schedule()
    }

    /** What failed is tried again on a new screen. */
    moved(screen) {
        if (!this.#config) return
        if (screen !== this.#screen) this.#failed.clear()
        this.#screen = screen
        this.schedule()
    }

    schedule(delay = 120) {
        clearTimeout(this.#timer)
        this.#timer = setTimeout(() => this.#run(), delay)
    }

    #paragraphs(doc) {
        let found = this.#found.get(doc)
        if (!found) {
            // A chapter that did not load holds only the error and Retry.
            found = doc.querySelector('p.mg-error') ? []
                : [...doc.body.querySelectorAll(PARAGRAPHS)]
                    .filter(el => !el.querySelector(BLOCKS) && !el.closest(LEFT_OUT))
                    .map(el => ({ el, lines: linesOf(el) }))
                    .filter(p => p.lines.length)
            this.#found.set(doc, found)
        }
        return found
    }

    #textFor(lines) {
        const parts = lines.map(line => this.#known.get(line))
        if (parts.includes(undefined) || !parts.some(Boolean)) return null
        return lines.map((line, i) => parts[i] || line).join('\n')
    }

    #run() {
        const config = this.#config
        if (!config) return
        for (const { doc, index } of this.#host.contents()) {
            if (this.#asked.has(doc)) continue
            this.#asked.add(doc)
            const lines = this.#paragraphs(doc).flatMap(p => p.lines)
                .filter(line => !this.#known.has(line))
            if (!lines.length) continue
            // Saved ones first: offline they are all there is.
            this.#reading++
            void this.#ask({ index, lines: [...new Set(lines)], cached: true }).finally(() => {
                this.#reading--
                if (this.#config) this.schedule(0)
            })
        }
        this.#apply()
        if (this.#fetching || this.#reading) return
        const wanted = this.#wanted()
        if (!wanted) return
        this.#fetching = true
        void this.#ask(wanted).finally(() => {
            this.#fetching = false
            if (this.#config) this.schedule(0)
        })
    }

    async #ask(request) {
        const config = this.#config
        let reply = null
        try {
            reply = await this.#host.ask(request)
        } catch (e) {
            console.warn(e)
        }
        if (config !== this.#config) return
        for (const [line, translation] of reply?.done ?? []) this.#known.set(line, translation)
        for (const line of reply?.failed ?? []) this.#failed.add(line)
        // No answer at all is a failure too, or it would be asked for again at once.
        if (!request.cached) {
            for (const line of request.lines) if (!this.#known.has(line)) this.#failed.add(line)
        }
        this.#apply()
    }

    /** The lines on screen and a page or two on that have no translation yet. */
    #wanted() {
        const range = this.#host.visible()
        if (!range) return null
        const here = range.startContainer.ownerDocument ?? range.startContainer
        // As the page has them: parts of one long section share its number.
        const contents = [...this.#host.contents()].sort((a, b) => before(a, b) ? -1 : 1)
        const from = contents.findIndex(c => c.doc === here)
        if (from < 0) return null
        // As much text as is on screen, for each page.
        let left = Math.max(range.toString().length, 400) * (1 + this.#config.ahead)
        for (const { doc, index } of contents.slice(from)) {
            const lines = []
            for (const { el, lines: own } of this.#paragraphs(doc)) {
                if (left <= 0) break
                if (doc === here && endsBefore(el, range) || !el.getClientRects().length) continue
                lines.push(...own.filter(line => !this.#known.has(line) && !this.#failed.has(line)))
                left -= own.join(' ').length
            }
            if (lines.length) return { index, lines: [...new Set(lines)] }
            if (left <= 0) break
        }
        return null
    }

    #apply() {
        const range = this.#host.visible()
        const changes = []
        for (const { doc } of this.#host.contents()) {
            for (const { el, lines } of this.#paragraphs(doc)) {
                const text = this.#textFor(lines)
                if (!text || el.getAttribute(ATTRIBUTE) === text) continue
                // A translation before the screen would push the text on it along.
                if (!this.#host.scrolled() && doc === range?.startContainer.ownerDocument
                    && endsBefore(el, range)) continue
                changes.push([el, text])
            }
        }
        if (!changes.length) return
        // Not under a menu, a card or a finger.
        if (this.#host.busy()) return this.schedule(400)
        this.#host.reflow(() => {
            for (const [el, text] of changes) el.setAttribute(ATTRIBUTE, text)
        })
    }

    #redraw() {
        const shown = this.#host.contents()
            .flatMap(({ doc }) => [...doc.querySelectorAll(`[${ATTRIBUTE}]`)])
        if (!shown.length) return
        this.#host.reflow(() => shown.forEach(el => el.removeAttribute(ATTRIBUTE)))
    }
}
