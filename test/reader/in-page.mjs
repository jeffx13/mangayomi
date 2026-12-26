export const helpers = () => {
    const t = (globalThis.t = {})
    t.sleep = ms => new Promise(r => setTimeout(r, ms))
    /** Polls [condition] for its first truthy value; else fails with [what] timed out. */
    t.until = async (condition, what, ms = 15000) => {
        const end = performance.now() + ms
        for (;;) {
            const value = await condition()
            if (value) return value
            if (performance.now() > end) throw new Error(`timed out waiting for ${what}`)
            await t.sleep(15)
        }
    }
    t.view = () => document.querySelector('foliate-view')
    t.contents = () => t.view().renderer.getContents()
    t.doc = (index = 0) => t.contents().find(c => c.index === index)?.doc
    t.at = () => __messages.length
    t.goToSection = (id, fraction = 0) => {
        const sections = t.view().book.sections
        const href = t.view().book.resources?.getItemByID?.(id)?.href ?? id
        const found = sections.findIndex(s => s.id === href)
        const index = found >= 0 ? found : Number(id)
        if (!Number.isInteger(index)) throw new Error(`no section ${id}`)
        return t.view().renderer.goTo({ index, anchor: () => fraction })
    }
    /** The messages after [at], of one [type] or all but the place, which the page may tell at any time. */
    t.since = (at, type) => __messages.slice(at).filter(m => type ? m.type === type : m.type !== 'relocate')
    t.select = (doc, text, nth = 0) => {
        const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT)
        let seen = 0
        for (let node; (node = walker.nextNode());) {
            for (let i = node.data.indexOf(text); i >= 0; i = node.data.indexOf(text, i + 1)) {
                if (seen++ < nth) continue
                const range = doc.createRange()
                range.setStart(node, i)
                range.setEnd(node, i + text.length)
                const sel = doc.getSelection()
                sel.removeAllRanges()
                sel.addRange(range)
                return range
            }
        }
        throw new Error(`no "${text}" in the page`)
    }
    t.menu = () => document.getElementById('menu')
    t.buttons = () => [...t.menu().querySelectorAll('button')].map(b => b.textContent || b.getAttribute('aria-label'))
    t.press = label => {
        const b = [...t.menu().querySelectorAll('button')]
            .find(x => (x.textContent || x.getAttribute('aria-label')) === label)
        if (!b) throw new Error(`no ${label} in the menu: ${t.buttons()}`)
        b.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, cancelable: true }))
        b.click()
    }
    /** [give] translates a line (null fails it), [saved] one kept from before. */
    t.translator = (give = line => `TR ${line}`, saved = () => null) => {
        const asked = []
        globalThis.__answer = m => {
            if (m.type !== 'translate') return null
            asked.push(m)
            const from = m.cached ? saved : give
            return {
                done: m.lines.map(line => [line, from(line)]).filter(([, is]) => is != null),
                failed: m.cached ? [] : m.lines.filter(line => give(line) == null),
            }
        }
        return asked
    }
    t.translate = (on = true) => reader.setOptions({ translate: on ? { lang: 'zh-Hans', by: 'google', ahead: 1 } : null })
    /** Where on screen [range] starts. */
    t.startOf = range => {
        const frame = range.startContainer.ownerDocument.defaultView.frameElement.getBoundingClientRect()
        const rect = [...range.getClientRects()].find(r => r.width && r.height)
        return { x: Math.round(frame.left + rect.left), y: Math.round(frame.top + rect.top) }
    }
    // WebKit lets no script make a Touch, so there an event carries plain ones.
    try { new Touch({ identifier: 1, target: document.body }) } catch {
        globalThis.Touch = class { constructor(init) { Object.assign(this, init) } }
        globalThis.TouchEvent = function (type, init = {}) {
            const event = new Event(type, init)
            for (const list of ['touches', 'targetTouches', 'changedTouches']) {
                Object.defineProperty(event, list, { value: init[list] ?? [] })
            }
            return event
        }
    }
    /** A tap on the page: the touch, then the click it sends. */
    t.tap = async (doc, x, y, { click = true } = {}) => {
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true }))
        await t.sleep(60)
        doc.dispatchEvent(new TouchEvent('touchend', { bubbles: true }))
        if (click) {
            const target = doc.elementFromPoint(x, y) ?? doc.body
            target.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true, clientX: x, clientY: y }))
        }
    }
}
