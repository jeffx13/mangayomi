const HAN = /[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]/gu

/** Chinese and Japanese have no spaces, so their characters count. */
export const wordCount = text => Math.round((text.match(HAN)?.length ?? 0) * 0.6)
    + (text.replace(HAN, ' ').match(/[\p{L}\p{N}]+(?:['’.,-][\p{L}\p{N}]+)*/gu)?.length ?? 0)

/** How long the text rests after a hand, or a new layout, moved it. */
const REST = 250

export class AutoScroll {
    #host
    #wpm = 200
    #on = false
    #hold = false
    #timer = null
    #last = 0
    // Scrolled: the text's place to a fraction of a pixel; null to take it from the page.
    #exact = 0
    #written = null
    #handAt = -Infinity
    /** Pixels a word takes in the section on screen. */
    #perWord = null
    #words = new WeakMap()
    #page = null
    #spent = 0
    #needed = null
    #turning = null

    constructor(host) {
        this.#host = host
    }

    get on() {
        return this.#on
    }

    get driving() {
        return this.#on && (this.#host.renderer().scrolled
            ? performance.now() - this.#handAt > 1000
            : this.#turning != null)
    }

    set({ on = this.#on, wpm = this.#wpm, hold = false } = {}) {
        this.#wpm = wpm
        this.#hold = !!hold
        this.#needed = null
        if (on === this.#on) return
        if (!on) return this.stop()
        this.#on = true
        this.#page = this.#turning = this.#written = null
        this.#spent = 0
        this.#handAt = -Infinity
        this.#last = performance.now()
        this.#schedule()
    }

    stop() {
        if (!this.#on) return
        this.#on = false
        cancelAnimationFrame(this.#timer)
        clearTimeout(this.#timer)
        const r = this.#host.renderer()
        if (r?.subpixelOffset) r.subpixelOffset = 0
    }

    relocated() {
        this.#perWord = this.#needed = null
    }

    rebase() {
        const r = this.#host.renderer()
        if (this.#on && r?.scrolled) this.#exact = this.#written = Math.abs(r.containerPosition)
    }

    #schedule() {
        // A page to turn needs no frames.
        this.#timer = this.#host.renderer()?.scrolled
            ? requestAnimationFrame(this.#tick)
            : setTimeout(this.#tick, 100)
    }

    #tick = () => {
        if (!this.#on) return
        const now = performance.now()
        // A page that was held up does not leap on.
        const dt = Math.min(now - this.#last, 150) / 1000
        this.#last = now
        const r = this.#host.renderer()
        const held = this.#hold || this.#host.busy()
        if (r.scrolled) this.#scroll(r, now, dt, held)
        else {
            if (r.subpixelOffset) r.subpixelOffset = 0
            this.#written = null
            if (!held) this.#read(r, now, dt)
        }
        if (this.#on) this.#schedule()
    }

    #seconds(words, least) {
        return Math.max(words / this.#wpm * 60, least)
    }

    #scroll(r, now, dt, held) {
        const position = Math.abs(r.containerPosition)
        if (this.#written == null || Math.abs(position - this.#written) > 1.5) {
            if (this.#written != null) this.#handAt = now
            this.#exact = this.#written = position
            this.#spent = 0
            r.subpixelOffset = 0
            return
        }
        if (held || now - this.#handAt < REST) return
        // Vertical writing scrolls across, towards negative offsets.
        const sign = r.scrollProp === 'scrollLeft' ? -1 : 1
        this.#perWord ??= this.#pace()
        this.#exact += this.#wpm / 60 * this.#perWord * dt
        const whole = Math.floor(this.#exact)
        if (whole !== this.#written) {
            r.containerPosition = sign * whole
            this.#written = Math.abs(r.containerPosition)
            // Held short: the text goes no further.
            if (whole - this.#written >= 1) {
                this.#exact = this.#written + 1
                return this.#atEnd(r, dt)
            }
            this.#spent = 0
        }
        // Scroll offsets are whole pixels, which slow text would step by.
        r.subpixelOffset = sign * (this.#exact - this.#written)
    }

    /** A chapter's last screen still gets the time to be read. */
    #atEnd(r, dt) {
        r.subpixelOffset = 0
        if (this.#turning) return
        if (r.atEnd) return this.#finish()
        this.#spent += dt
        if (this.#spent < this.#seconds(this.#host.screen().words / 2, 2)) return
        this.#spent = 0
        this.#turning = Promise.resolve(this.#host.turn()).finally(() => {
            this.#turning = this.#written = null
        })
    }

    #read(r, now, dt) {
        const page = this.#host.page()
        if (page !== this.#page) {
            this.#page = page
            this.#spent = 0
            this.#needed = this.#turning = null
        }
        // Given up on after a while: a turn may be ignored.
        if (this.#turning && now - this.#turning < 4000) return
        this.#turning = null
        this.#spent += dt
        if (this.#needed == null) {
            const { words, picture } = this.#host.screen()
            this.#needed = this.#seconds(words, picture ? 5 : 2)
        }
        if (this.#spent < this.#needed) return
        if (r.atEnd) return this.#finish()
        this.#spent = 0
        this.#turning = now
        this.#host.turn()
    }

    /** Text height per word, kept near what lines of this size hold. */
    #pace() {
        const doc = this.#host.section()
        if (!doc?.body) return 2
        if (!this.#words.has(doc)) this.#words.set(doc, wordCount(doc.body.textContent))
        const words = this.#words.get(doc)
        const style = doc.defaultView.getComputedStyle(doc.body.querySelector('p') ?? doc.body)
        const line = parseFloat(style.lineHeight) || 1.5 * parseFloat(style.fontSize)
        // Pictures or a title alone: as a line of ten words.
        if (words < 30) return line / 10
        const height = doc.documentElement.getBoundingClientRect().height
        return Math.min(Math.max(height / words, line / 30), line / 2)
    }

    #finish() {
        this.stop()
        this.#host.ended()
    }
}
