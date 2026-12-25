import { test } from './registry.mjs'

const slowHelpers = () => {
    t.slowBook = async (titles, answers) => {
        const body = n => `<!DOCTYPE html><html><body><p>Chapter ${n}. Some text.</p></body></html>`
        globalThis.__answer = m => m.type === 'section' ? answers(m.index, body) ?? body(m.index) : null
        const at = t.at()
        await reader.open({ sections: titles.map(title => ({ title })), title: 'Web', language: 'en' })
        await t.until(() => t.since(at, 'relocate')[0], 'the first page')
        return at
    }
    t.mark = () => {
        const el = document.getElementById('loading')
        return el.hidden ? null : el.textContent
    }
}

test('a failed web chapter of a source with an update offers it', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type !== 'section' ? null
            : m.index === 1 ? Promise.reject(new Error('gone'))
                : `<!DOCTYPE html><html><body><p>Chapter ${m.index} text.</p></body></html>`
        await reader.open({
            sections: [{ title: 'One' }, { title: 'Two' }],
            title: 'Web', language: 'en',
            options: {
                labels: { retry: 'Retry', update: 'Update Demo' },
                theme: { bg: '#ffffff', fg: '#102030', link: '#ff0000' },
            },
        })
        await t.goToSection('1', 0)
        await t.until(() => t.doc(1)?.querySelector('.mg-error'), 'the error')
        const colors = [...t.doc(1).querySelectorAll('a')]
            .map(a => t.doc(1).defaultView.getComputedStyle(a).color)
        t.doc(1).querySelector('a[href="#mg-update"]').click()
        await t.until(() => window.__messages.some(m => m.type === 'update'), 'the message')
        return { text: t.doc(1).body.textContent, colors }
    })
    assert.equal(r.text, 'goneRetryUpdate Demo')
    // Buttons, in the page's text color rather than a link's.
    assert.deepEqual(r.colors, ['rgb(16, 32, 48)', 'rgb(16, 32, 48)'])
})

test("a web chapter that never comes gives up in the app's words, and Retry brings it", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const realTimeout = globalThis.setTimeout
        // Shorten the 45 s wait.
        globalThis.setTimeout = (fn, ms, ...a) => realTimeout(fn, ms === 45000 ? 200 : ms, ...a)
        const chapter = i => `<!DOCTYPE html><html><body><p>Chapter ${i} text.</p></body></html>`
        let answer = i => i === 1 ? new Promise(() => {}) : chapter(i)
        globalThis.__answer = m => m.type === 'section' ? answer(m.index) : null
        await reader.open({
            sections: [{ title: 'One' }, { title: 'Two' }, { title: 'Three' }],
            title: 'Web', language: 'en',
            options: { labels: { retry: 'Réessayer', slow: 'Trop lent.' } },
        })
        await t.goToSection('1', 0)
        const failed = await t.until(() => t.doc(1)?.querySelector('.mg-error'), 'the error')
        globalThis.setTimeout = realTimeout
        const shown = t.doc(1).body.textContent
        answer = i => chapter(i)
        t.doc(1).querySelector('a[href^="#mg-retry-"]').click()
        await t.until(() => !t.doc(1).querySelector('.mg-error'), 'the chapter')
        return { failed: !!failed, shown, after: t.doc(1).body.textContent }
    })
    assert.equal(r.shown, 'Trop lent.Réessayer')
    assert.equal(r.after, 'Chapter 1 text.')
})

test('a web chapter fetched for a search is not kept, and no timer is left', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const realSet = globalThis.setTimeout, realClear = globalThis.clearTimeout
        const pending = new Set()
        globalThis.setTimeout = (fn, ms, ...a) => {
            const id = realSet(fn, ms, ...a)
            if (ms === 45000) pending.add(id)
            return id
        }
        globalThis.clearTimeout = id => { pending.delete(id); realClear(id) }
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}.</p></body></html>` : null
        await reader.open({
            sections: [{ title: 'A' }, { title: 'B' }, { title: 'C' }, { title: 'D' }, { title: 'E' }],
            title: 'Web', language: 'en',
        })
        await t.until(() => t.doc(0), 'chapter one')
        const book = t.view().book
        const at = t.at()
        await book.sections[4].createDocument()
        await book.sections[4].createDocument()
        const fetched = t.since(at, 'section').filter(m => m.index === 4).length
        await t.sleep(50)
        globalThis.setTimeout = realSet
        globalThis.clearTimeout = realClear
        return { fetched, timers: pending.size }
    })
    assert.equal(r.fetched, 2)
    assert.equal(r.timers, 0)
})

test('a web novel opens at the chapter stored for it', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}.</p></body></html>` : null
        const at = t.at()
        await reader.open({
            sections: [{ title: 'One' }, { title: 'Two' }, { title: 'Three' }],
            title: 'Web', language: 'en', position: { section: '2', fraction: 0 },
        })
        const here = await t.until(() => t.since(at, 'relocate').at(-1), 'the page')
        return here.index
    })
    assert.equal(r, 2)
})

/** `t.slowBook(titles, answers)`: `answers(i, body)` gives chapter i's text. */

test('a chapter that failed to load says so, until it is fetched again', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        let broken = true
        const at = await t.slowBook(['One', 'Two', 'Three'], (i, body) => i === 1 && broken
            ? Promise.reject(new Error('no answer')) : null)
        await reader.next()
        const on = i => t.since(at, 'relocate').filter(m => m.index === i)
        await t.until(() => on(1).length, 'the error page')
        const failing = on(1).at(-1)
        broken = false
        await reader.retry()
        await t.until(() => on(1).length > 1 || !t.doc(1)?.querySelector('.mg-error'), 'the chapter')
        await t.sleep(100)
        return { before: on(0).at(-1), failing, fixed: on(1).at(-1), text: t.doc(1)?.body.textContent }
    })
    assert.ok(!('failed' in r.before))
    assert.equal(r.failing.failed, true)
    assert.match(r.text, /Chapter 1/)
    assert.ok(!('failed' in r.fixed), 'still failed after the retry')
})

test('a chapter that fails as it opens keeps the place it was opened at', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const sections = ['One', 'Two', 'Three'].map(title => ({ title }))
        const text = i => `<!DOCTYPE html><html><body>${Array.from({ length: 80 },
            (_, n) => `<p>Chapter ${i}, paragraph ${n}. ${'Some more text. '.repeat(12)}</p>`).join('')}</body></html>`
        let broken = false
        globalThis.__answer = m => m.type !== 'section' ? null
            : broken && m.index === 2 ? Promise.reject(new Error('offline')) : text(m.index)
        const out = []
        for (const options of [{ view: 'paged' }, { view: 'scrolled' }]) {
            const open = position => reader.open({ sections, title: 'Web', language: 'en', position, options })
            const here = async (what, ok) => {
                const at = t.at()
                await what()
                await t.until(() => t.since(at, 'relocate').some(ok), 'the place')
                await t.sleep(300)
                return t.since(at, 'relocate').at(-1)
            }
            const before = await here(() => open({ section: '2', fraction: 0.6 }), m => m.index === 2)
            broken = true
            const failing = await here(() => open({ cfi: before.stored, index: 2 }), () => true)
            broken = false
            const fixed = await here(() => reader.retry(), m => !m.failed)
            out.push([before, failing, fixed].map(m =>
                ({ index: m.index, failed: !!m.failed, f: m.sectionFraction, pages: m.pagesLeft })))
        }
        return out
    })
    for (const [before, failing, fixed] of r) {
        assert.equal(before.index, 2)
        assert.ok(before.f > 0.5, `opened at ${before.f}`)
        assert.deepEqual([failing.index, failing.failed], [2, true])
        assert.deepEqual([fixed.index, fixed.failed], [2, false])
        assert.ok(Math.abs(fixed.f - before.f) < 0.03, `${before.f} before, ${fixed.f} after the retry`)
        assert.equal(fixed.pages, before.pages)
    }
})

test('the last screen of a web chapter says so', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const text = i => `<!DOCTYPE html><html><body>${Array.from({ length: 16 },
            (_, n) => `<p>Chapter ${i}, paragraph ${n}. ${'Some more text. '.repeat(12)}</p>`).join('')}</body></html>`
        globalThis.__answer = m => m.type === 'section' ? text(m.index) : null
        const out = {}
        for (const [name, options] of Object.entries({
            paged: { view: 'paged' }, scrolled: { view: 'scrolled' }, stopping: { view: 'scrolled', continuous: false } })) {
            const at = t.at()
            await reader.open({
                sections: ['One', 'Two', 'Three'].map(title => ({ title })), title: 'Web', language: 'en',
                position: { section: '1', fraction: 0 }, options,
            })
            const all = () => t.since(at, 'relocate').filter(m => m.index === 1)
            await t.until(() => all().length, 'the chapter')
            // Screen by screen, to its end or a little into the next one.
            for (let i = 0; i < 40 && t.since(at, 'relocate').at(-1).index === 1; i++) {
                const seen = t.since(at, 'relocate').length
                if (options.view === 'scrolled') {
                    const c = t.view().renderer.shadowRoot.getElementById('container')
                    const top = c.scrollTop
                    c.scrollTop += 420
                    if (c.scrollTop === top) break
                } else await reader.next()
                await t.until(() => t.since(at, 'relocate').length > seen, 'the next screen')
            }
            out[name] = all().map(m => !!m.sectionEnd)
        }
        return out
    })
    for (const [name, ends] of Object.entries(r)) {
        assert.ok(ends.length > 2, `${name}: ${ends}`)
        assert.ok(ends.at(-1), `${name}: the end was not told: ${ends}`)
        assert.equal(ends.indexOf(true), ends.lastIndexOf(false) + 1, `${name}: told too early: ${ends}`)
    }
})

test('a scrolled chapter shorter than half the screen is the one gone to, and the last one at the end', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const text = i => `<!DOCTYPE html><html><body>${Array.from({ length: i % 2 ? 1 : 30 },
            (_, n) => `<p>Chapter ${i}, paragraph ${n}.</p>`).join('')}</body></html>`
        globalThis.__answer = m => m.type === 'section' ? text(m.index) : null
        const at = t.at()
        await reader.open({
            sections: ['0', '1', '2', '3'].map(title => ({ title })), title: 'Web', language: 'en',
            position: { section: '1', fraction: 0 }, options: { view: 'scrolled' },
        })
        const here = () => t.since(at, 'relocate').at(-1)
        await t.until(here, 'the place')
        await t.until(() => t.doc(3), 'the chapters below')
        await t.sleep(400)
        const opened = { ...here(), top: t.doc(1).defaultView.frameElement.getBoundingClientRect().top }
        const c = t.view().renderer.shadowRoot.getElementById('container')
        c.scrollTop += 100
        const on = await t.until(() => here().reason === 'scroll' && here(), 'the scroll')
        c.scrollTop = c.scrollHeight
        const end = await t.until(() => here() !== on && here(), 'the end')
        return { top: opened.top,
            at: [opened, on, end].map(m => [m.index, m.sectionFraction, !!m.sectionEnd, m.atEnd]) }
    })
    assert.ok(Math.abs(r.top) < 60, `opened ${r.top} px down the screen`)
    assert.deepEqual(r.at[0], [1, 0, true, false])
    assert.deepEqual([r.at[1][0], r.at[1][3]], [2, false])
    assert.deepEqual(r.at[2], [3, 0, true, true])
})

test('scrolling on while the chapters ahead load is not undone', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const text = i => `<!DOCTYPE html><html><body>${Array.from({ length: 40 },
            (_, n) => `<p>Chapter ${i}, paragraph ${n}.</p>`).join('')}</body></html>`
        const waiting = []
        let slow = false
        globalThis.__answer = m => m.type !== 'section' ? null : !slow ? text(m.index)
            : new Promise(done => waiting.push(() => done(text(m.index))))
        const at = t.at()
        await reader.open({
            sections: Array.from({ length: 8 }, (_, i) => ({ title: `${i}` })), title: 'Web', language: 'en',
            options: { view: 'scrolled' },
        })
        const here = () => t.since(at, 'relocate').at(-1)
        await t.until(() => t.doc(2), 'the chapters ahead')
        await t.sleep(500)
        slow = true
        await reader.goTo('2')
        await t.until(() => here().index === 2 && waiting.length, 'chapter 2')
        const c = t.view().renderer.shadowRoot.getElementById('container')
        const top = () => t.doc(2).defaultView.frameElement.getBoundingClientRect().top
        const start = top()
        c.scrollTop += 300
        // Told while they still load.
        await t.until(() => here().reason === 'scroll', 'the new place')
        slow = false
        while (waiting.length) {
            waiting.pop()()
            await t.sleep(200)
        }
        await t.sleep(400)
        return { moved: start - top(), index: here().index, at: here().sectionFraction }
    })
    assert.ok(Math.abs(r.moved - 300) < 2, `went back ${300 - r.moved} px`)
    assert.equal(r.index, 2)
    assert.ok(r.at > 0, 'the new place was not told')
})

test('a quick fetch of the next chapter shows no mark', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        const at = await t.slowBook(['One', 'Two'], (i, body) => i === 1
            ? new Promise(r => setTimeout(() => r(body(1)), 100)) : null)
        const seen = []
        const watch = setInterval(() => seen.push(t.mark()), 30)
        await reader.next()
        await t.sleep(300)
        clearInterval(watch)
        return seen.filter(Boolean)
    })
    assert.deepEqual(r, [])
})

test('a chapter still being fetched shows its title after a moment, in the theme', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        let open
        await t.slowBook(['One', 'Two'], (i, body) => i === 1 ? new Promise(r => { open = () => r(body(1)) }) : null)
        const out = {}
        // Fetched ahead for a good while, with no turn: the page stays.
        await t.sleep(700)
        out.ahead = t.mark()
        globalThis.turn = reader.next()
        globalThis.openTwo = open
        await t.sleep(250)
        out.early = t.mark()
        await t.until(() => t.mark(), 'the mark', 1500)
        const el = document.getElementById('loading')
        await t.sleep(350)
        const style = getComputedStyle(el)
        return { ...out, shown: t.mark(), role: el.getAttribute('role'), taps: style.pointerEvents, bg: style.backgroundColor }
    })
    await page.shot('loading-light')
    await page.evaluate(() => reader.setOptions({ theme: { bg: '#000000', fg: '#e5e5e7', link: '#8ab4ff', dark: true } }))
    await page.shot('loading-dark')
    const after = await page.evaluate(async () => {
        const dark = getComputedStyle(document.getElementById('loading')).backgroundColor
        openTwo()
        await turn
        await t.sleep(50)
        return { dark, gone: t.mark() }
    })
    assert.deepEqual({ ahead: r.ahead, early: r.early }, { ahead: null, early: null })
    assert.equal(r.shown, 'Two')
    assert.equal(r.role, 'status')
    assert.equal(r.taps, 'none')
    assert.equal(r.bg, 'rgb(255, 255, 255)')
    assert.equal(after.dark, 'rgb(0, 0, 0)')
    assert.equal(after.gone, null)
})

test('the loading mark goes when the chapter turns out to have failed', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        await t.slowBook(['One', 'Two'], (i, body) => i === 1
            ? new Promise((_, no) => setTimeout(() => no(new Error('no answer')), 700)) : null)
        reader.next()
        await t.until(() => t.mark(), 'the mark', 1500)
        const failing = t.mark()
        await t.until(() => !t.mark(), 'the mark to go with the error page', 1500)
        return { failing, error: !!t.doc(1)?.querySelector('.mg-error') }
    })
    assert.deepEqual(r, { failing: 'Two', error: true })
})

test('a turn at a chapter\'s end waits for the next chapter, not the ones after', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        const open = []
        const at = await t.slowBook(['One', 'Two', 'Three', 'Four'], (i, body) => i
            ? new Promise(r => { open[i] = () => r(body(i)) }) : null)
        const turn = reader.next().then(() => 'turned')
        await t.until(() => open[1], 'the fetch')
        open[1]()
        const done = await Promise.race([turn, t.sleep(3000).then(() => 'still waiting')])
        await t.sleep(100)
        const here = t.since(at, 'relocate').at(-1).index
        open[2]?.()
        open[3]?.()
        await t.sleep(300)
        return { done, here, later: t.since(at, 'relocate').at(-1).index }
    })
    assert.deepEqual(r, { done: 'turned', here: 1, later: 1 })
})

test('while the next chapter loads, the page still turns back and jumps', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        const long = `<!DOCTYPE html><html><body>${'<p>Words to fill several pages of the chapter.</p>'.repeat(200)}</body></html>`
        const run = async leave => {
            let open
            const at = await t.slowBook(['One', 'Two', 'Three'], (i, body) => i === 0 ? long
                : i === 1 ? new Promise(r => { open = () => r(body(1)) }) : null)
            await reader.goToFraction(0.33)
            await t.until(() => open, 'the fetch')
            for (let i = 0; i < 60 && t.view().renderer.page < t.view().renderer.pages - 1; i++) await reader.next()
            const last = t.since(at, 'relocate').at(-1)
            reader.next()
            await t.sleep(50)
            await leave()
            await t.sleep(400)
            const left = t.since(at, 'relocate').at(-1)
            open()
            await t.sleep(600)
            const after = t.since(at, 'relocate').at(-1)
            return { last: last.index, left: left.index, back: left.sectionFraction < last.sectionFraction,
                after: after.index, moved: after.sectionFraction !== left.sectionFraction }
        }
        return { back: await run(() => reader.prev()), jump: await run(() => reader.goTo('2')) }
    })
    assert.deepEqual(r.back, { last: 0, left: 0, back: true, after: 0, moved: false })
    assert.deepEqual([r.jump.last, r.jump.left, r.jump.after], [0, 2, 2])
})

test('under the app\'s curl, a turn to a chapter still loading lets go of the page', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        let open
        const at = await t.slowBook(['One', 'Two', 'Three'], (i, body) => i === 1
            ? new Promise(r => { open = () => r(body(1)) }) : null)
        // A turn the finger may still take back is not begun.
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const provisional = await reader.turnNow(true, true)
        const unmarked = t.mark()
        const turned = await Promise.race([reader.turnNow(true), t.sleep(2000).then(() => 'still held')])
        const mark = t.mark()
        open()
        await t.until(() => t.since(at, 'relocate').some(m => m.index === 1), 'chapter two', 2000)
        await t.sleep(50)
        return { provisional, unmarked, turned, mark, after: t.mark() }
    })
    assert.deepEqual(r, { provisional: 'later', unmarked: null, turned: false, mark: 'Two', after: null })
})

test('a jump to a chapter not yet fetched shows its title, until the chapter shows', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        let open
        const at = await t.slowBook(['One', 'Two', 'Three'], (i, body) => i === 2
            ? new Promise(r => { open = () => r(body(2)) }) : null)
        const jump = reader.goTo('2')
        await t.until(() => t.mark(), 'the mark', 1500)
        const shown = t.mark()
        open()
        await jump
        await t.until(() => t.since(at, 'relocate').some(m => m.index === 2), 'chapter three')
        await t.sleep(50)
        return { shown, after: t.mark() }
    })
    assert.deepEqual(r, { shown: 'Three', after: null })
})

test("a web novel's counts are not made up", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><body><p>${'word '.repeat(800)}</p></body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        const at = t.at()
        await reader.open({ sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'en' })
        await t.until(() => t.since(at, 'relocate')[0], 'the first page')
        return t.since(at, 'relocate')[0]
    })
    assert.equal(r.location, null)
    assert.equal(r.time.total, null)
    assert.ok(r.time.section > 1 && r.time.section <= 2.5, `${r.time.section} min`)
})

test("a web chapter's time left counts bytes, as an EPUB's does, once per chapter", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><body>${`<p>${'汉字'.repeat(750)}</p>`.repeat(2)}</body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        let encoded = 0
        const encode = TextEncoder.prototype.encode
        TextEncoder.prototype.encode = function (...a) { encoded++; return encode.apply(this, a) }
        const at = t.at()
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'zh' })
        await t.until(() => t.since(at, 'relocate')[0], 'the first page')
        for (let i = 0; i < 3; i++) {
            const n = t.since(at, 'relocate').length
            await reader.next()
            await t.until(() => t.since(at, 'relocate').length > n, 'the next page').catch(() => {})
        }
        await t.sleep(100)
        TextEncoder.prototype.encode = encode
        return { first: t.since(at, 'relocate')[0], count: t.since(at, 'relocate').length, encoded }
    })
    // 3,000 characters, each 3 bytes, at 1,600 bytes a minute
    assert.ok(Math.abs(r.first.time.section - 9000 / 1600) < 1e-6, `${r.first.time.section} min`)
    assert.ok(r.count > 1, 'the chapter turned pages')
    assert.equal(r.encoded, 1)
})
