// The page tests run.mjs runs. Each gets a fresh page on the test book
// (chapter one starts "The coaches left London at dawn") and runs code in
// it with `page.evaluate`; `t` there is run.mjs's helpers.
export const tests = []
const test = (name, run) => tests.push({ name, run })

test('the book opens on its first chapter', async (page, assert) => {
    const r = await page.evaluate(() => ({
        opened: __messages.find(m => m.type === 'opened'),
        text: t.doc(0)?.querySelector('#dawn')?.textContent,
    }))
    assert.equal(r.opened.sections, 3)
    assert.match(r.text, /^The coaches left London at dawn/)
})

test('an option that changes nothing lays nothing out again', async (page, assert) => {
    const r = await page.evaluate(() => {
        const renderer = t.view().renderer
        const count = { renders: 0, styles: 0 }
        const render = renderer.render.bind(renderer)
        renderer.render = (...a) => { count.renders++; return render(...a) }
        const setStyles = renderer.setStyles.bind(renderer)
        renderer.setStyles = (...a) => { count.styles++; return setStyles(...a) }
        for (let i = 0; i < 5; i++) reader.setOptions({})
        const same = { ...count }
        reader.setOptions({ fontSize: 120 })
        return { same, font: { ...count } }
    })
    assert.deepEqual(r.same, { renders: 0, styles: 0 })
    assert.equal(r.font.styles, 1)
})

// ---------------------------------------------------------------------------
// Looking words up
// ---------------------------------------------------------------------------

test('a long-pressed word opens its card at once, and the menu shows', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        t.select(t.doc(0), 'coaches')
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        await t.until(() => !t.menu().hidden, 'the menu')
        return { lookup, buttons: t.buttons() }
    })
    await page.shot('selection-menu')
    assert.equal(r.lookup.text, 'coaches')
    assert.match(r.lookup.context, /^The coaches left London at dawn, and by noon/)
    assert.deepEqual(r.buttons, ['Copy', 'Look up', 'Translate', 'Highlight', 'Note'])
    assert.equal(r.lookup.side, null, 'the side used last')
    assert.ok(r.lookup.top < r.lookup.bottom, 'where the words are')
})

test('a phrase gets the menu, and is looked up ahead, without the card', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        t.select(t.doc(0), 'left London at')
        await t.until(() => !t.menu().hidden, 'the menu')
        await t.sleep(200)
        return t.since(at).map(m => `${m.type}:${m.text ?? ''}`)
    })
    assert.deepEqual(r.filter(m => !m.startsWith('relocate')), ['prefetch:left London at', 'menu:'])
})

test('with instant lookup off, a word gets the menu only', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        const at = t.at()
        t.select(t.doc(0), 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        await t.sleep(200)
        return t.since(at).map(m => m.type).filter(m => m !== 'relocate')
    })
    assert.deepEqual(r, ['prefetch', 'menu'])
})

test("the menu's own tap keeps the card, and marks the word once the selection goes", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const marks = () => t.contents().find(c => c.doc === doc).overlayer.element.childElementCount
        t.select(doc, 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const before = marks()
        const at = t.at()
        t.press('Look up')
        // As on iOS: tapping the menu clears the book's selection.
        doc.getSelection().removeAllRanges()
        await t.sleep(1700)
        return {
            sent: t.since(at).map(m => `${m.type}:${m.side}`),
            added: marks() - before,
        }
    })
    assert.deepEqual(r.sent, ['lookup:dictionary'])
    assert.equal(r.added, 1, 'the looked-up word is marked')
})

test('Translate opens the card on its translation side', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        t.select(t.doc(0), 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Translate')
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        return { text: lookup.text, side: lookup.side }
    })
    assert.deepEqual(r, { text: 'coaches', side: 'translate' })
})

test('a passage gets Translate but not Look up, and punctuation neither', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        const doc = t.doc(0)
        const menuFor = async text => {
            t.select(doc, text)
            await t.sleep(250)
            await t.until(() => !t.menu().hidden, 'the menu')
            return t.buttons()
        }
        const passage = await menuFor('left London at dawn, and by noon')
        const at = t.at()
        const comma = await menuFor(', ')
        return { passage, comma, sent: t.since(at).map(m => m.type).filter(m => m !== 'relocate') }
    })
    assert.deepEqual(r.passage, ['Copy', 'Translate', 'Highlight', 'Note'])
    assert.deepEqual(r.comma, ['Copy', 'Highlight', 'Note'])
    assert.deepEqual(r.sent, ['menu'], 'nothing looked up ahead')
})

test('the same word elsewhere opens its card again, and the same place does not', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const at = t.at()
        t.select(doc, 'coaches', 1)
        await t.until(() => t.since(at, 'lookup').length === 1, 'the first card')
        t.select(doc, 'coaches', 1)
        await t.sleep(600)
        const again = t.since(at, 'lookup').length
        t.select(doc, 'coaches', 2)
        await t.until(() => t.since(at, 'lookup').length === 2, 'the second card')
        const [first, second] = t.since(at, 'lookup')
        return { again, first: first.cfi, second: second.cfi, context: second.context }
    })
    assert.equal(r.again, 1, 'reselecting the same words sends nothing')
    assert.notEqual(r.first, r.second, 'a new place')
    assert.equal(r.context, 'The coaches were empty.')
})

test('a tap on the page closes the card within a moment', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        t.select(doc, 'coaches')
        await t.until(() => __messages.some(m => m.type === 'lookup'), 'the card')
        const at = t.at()
        // On iOS, a tap that clears the selection sends no click.
        await t.tap(doc, 0, 0, { click: false })
        doc.getSelection().removeAllRanges()
        const t0 = performance.now()
        await t.until(() => t.since(at, 'lookupClose').length, 'the card to close', 3000)
        return Math.round(performance.now() - t0)
    })
    assert.ok(r < 800, `closed after ${r} ms`)
})

test('a page-turn key closes the card instead of turning the page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        t.select(t.doc(0), 'coaches')
        await t.until(() => __messages.some(m => m.type === 'lookup'), 'the card')
        const before = t.view().renderer.page
        const at = t.at()
        dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true }))
        await t.sleep(300)
        return {
            sent: t.since(at).map(m => m.type).filter(m => m !== 'relocate'),
            same: t.view().renderer.page === before,
        }
    })
    assert.deepEqual(r.sent, ['lookupClose'])
    assert.ok(r.same, 'the page stayed')
})

test("a word whose place can't be worked out still gets its card", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const view = t.view()
        const getCFI = view.getCFI
        // Only for the word: the viewer's own calls keep working.
        view.getCFI = (index, range) => {
            if (range?.toString() === 'travellers') throw new Error('the section is gone')
            return getCFI.call(view, index, range)
        }
        try {
            const at = t.at()
            t.select(t.doc(0), 'travellers')
            const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
            await t.sleep(300)
            return { text: lookup.text, cfi: lookup.cfi, errors: t.since(at, 'error').map(m => m.message) }
        } finally {
            view.getCFI = getCFI
        }
    })
    assert.equal(r.text, 'travellers')
    assert.equal(r.cfi, null)
    assert.deepEqual(r.errors, ['lookup: the section is gone'], 'reported')
})

test('an edge tap tells the app, which hides its bars, and turns the page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const frame = doc.defaultView.frameElement.getBoundingClientRect()
        const before = t.view().renderer.page
        const at = t.at()
        // At once: the page's first moment takes taps too.
        await t.tap(doc, innerWidth - 10 - frame.left, innerHeight / 2 - frame.top)
        await t.until(() => t.view().renderer.page !== before, 'the next page')
        return t.since(at).map(m => m.type).filter(m => m !== 'relocate' && m !== 'jumped')
    })
    assert.deepEqual(r, ['edgeTap'])
})

test('Copy ends the lookup and the selection', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        t.select(doc, 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Copy')
        await t.sleep(600)
        return {
            sent: t.since(at).map(m => `${m.type}:${m.text ?? ''}`),
            selected: doc.getSelection().toString(),
            menu: !t.menu().hidden,
        }
    })
    assert.deepEqual(r.sent, ['copy:coaches', 'lookupClose:'])
    assert.equal(r.selected, '')
    assert.equal(r.menu, false)
})

// ---------------------------------------------------------------------------
// Web chapters, and a page that stalls
// ---------------------------------------------------------------------------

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
        await reader.goToSection('1', 0)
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

test('a page busy for seconds is reported as a stall', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        const start = performance.now()
        while (performance.now() - start < 2600) { /* busy */ }
        return t.until(() => t.since(at, 'stall')[0], 'the stall report')
    })
    assert.ok(r.ms >= 2000, `${r.ms} ms`)
})

// ---------------------------------------------------------------------------
// Highlights and notes
// ---------------------------------------------------------------------------

/** Highlights [text] in chapter one from the menu; the annotation sent. */
const highlightIn = async (page, text) => page.evaluate(async text => {
    reader.setOptions({ instantLookup: false })
    t.select(t.doc(0), text)
    await t.until(() => !t.menu().hidden, 'the menu')
    const at = t.at()
    t.press('Highlight')
    return t.until(() => t.since(at, 'annotation')[0]?.annotation, 'the highlight')
}, text)

test('Note draws nothing until a note is written', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const marks = () => t.contents().find(c => c.doc === doc).overlayer.element.childElementCount
        reader.setOptions({ instantLookup: false })
        t.select(doc, 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const before = marks()
        const at = t.at()
        t.press('Note')
        await t.sleep(300)
        return { sent: t.since(at).map(m => `${m.type}:${m.draft ?? ''}`), added: marks() - before }
    })
    assert.deepEqual(r.sent, ['note:true'])
    assert.equal(r.added, 0)
})

test("a highlight's menu fits a phone, its note shown, with a dot on the page", async (page, assert) => {
    const a = await highlightIn(page, 'travellers')
    const r = await page.evaluate(async a => {
        const doc = t.doc(0)
        reader.hideMenu()
        reader.addAnnotation({ ...a, note: 'By road, not rail.' })
        // foliate draws it once it has resolved its position.
        const svg = t.contents().find(c => c.doc === doc).overlayer.element
        const dot = await t.until(() => svg.querySelector('circle'), 'the dot', 2000)
            .catch(() => null)
        const range = t.select(doc, 'travellers')
        const rect = range.getBoundingClientRect()
        doc.getSelection().removeAllRanges()
        doc.body.dispatchEvent(new MouseEvent('click', {
            bubbles: true, clientX: rect.left + 2, clientY: rect.top + rect.height / 2,
        }))
        await t.until(() => !t.menu().hidden, 'the menu')
        const box = t.menu().getBoundingClientRect()
        const clipped = [...t.menu().querySelectorAll('button')]
            .filter(b => b.getBoundingClientRect().right > box.right + 0.5)
            .map(b => b.textContent || b.getAttribute('aria-label'))
        return {
            dot: !!dot,
            preview: t.menu().querySelector('.preview')?.textContent,
            width: box.width, clipped,
        }
    }, a)
    await page.shot('highlight-menu')
    assert.equal(r.dot, true, 'a dot marks the note')
    assert.equal(r.preview, 'By road, not rail.')
    assert.ok(r.width <= 390 - 16, `the menu is ${r.width} px wide`)
    assert.deepEqual(r.clipped, [])
})

test("a highlight's look is kept for the next one", async (page, assert) => {
    await highlightIn(page, 'travellers')
    const r = await page.evaluate(async () => {
        const at = t.at()
        t.press('green')
        const style = await t.until(() => t.since(at, 'highlightStyle')[0], 'the style')
        reader.hideMenu()
        return { style: { color: style.color, underline: style.underline } }
    })
    assert.deepEqual(r.style, { color: 'green', underline: false })
    const next = await highlightIn(page, 'dawn')
    assert.equal(next.color, 'green')
})

// ---------------------------------------------------------------------------
// The page's own bugs, kept fixed
// ---------------------------------------------------------------------------

test('a bookmark anywhere on the page marks the page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const point = doc.createRange()
        point.setStart(doc.querySelector('#war').firstChild, 5)
        const cfi = t.view().getCFI(0, point)
        reader.addAnnotation({ id: 'b1', kind: 'bookmark', cfi, index: 0, text: '', created: 1, updated: 1 })
        await reader.next()
        await reader.prev()
        return t.until(() => __messages.filter(m => m.type === 'relocate').at(-1)?.bookmark, 'the bookmark')
    })
    assert.equal(r, 'b1')
})

test("a word's sentence is the one it was picked in", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        t.select(t.doc(0), 'coaches', 2) // the third: "The coaches were empty."
        return (await t.until(() => t.since(at, 'lookup')[0], 'the card')).context
    })
    assert.equal(r, 'The coaches were empty.')
})

test("a word's sentence keeps past abbreviations and numbers, and near the word", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const context = async word => {
            const at = t.at()
            t.select(t.doc(0), word)
            return (await t.until(() => t.since(at, 'lookup')[0], 'the card')).context
        }
        const quay = await context('quay')
        reader.hideMenu()
        const zephyr = await context('zephyr')
        return { quay, zephyr, runOn: t.doc(0).getElementById('runon').textContent }
    })
    assert.equal(r.quay, 'Then Mr. Pickwick saw the lanterns by the quay, e.g. three of them, glowing 3.5 miles off.')
    assert.ok(r.zephyr.includes('zephyr') && r.zephyr.length <= 406, r.zephyr)
    assert.ok(r.runOn.includes(` ${r.zephyr} `), 'whole words from the paragraph')
})

test('the same words keep one highlight', async (page, assert) => {
    const first = await highlightIn(page, 'travellers')
    const second = await page.evaluate(async () => {
        reader.hideMenu()
        t.select(t.doc(0), 'travellers')
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Highlight')
        await t.until(() => t.menu().classList.contains('stack'), "the highlight's menu")
        return t.since(at, 'annotation').length
    })
    assert.ok(first.id)
    assert.equal(second, 0, 'no second highlight')
})

test("a web chapter's link to its own note stays in that chapter", async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}<a href="#n${m.index}">*</a></p>`
                + `<p id="n${m.index}">Note of chapter ${m.index}.</p></body></html>`
            : null
        await reader.open({
            sections: [{ title: 'One' }, { title: 'Two' }, { title: 'Three' }],
            title: 'Web', language: 'en',
        })
        await reader.goToSection('2', 0)
        await t.until(() => t.doc(2)?.querySelector('a'), 'chapter three')
        const book = t.view().book
        return book.resolveHref(book.sections[2].resolveHref('#n2'))?.index
    })
    assert.equal(r, 2)
})

test('Curl turns the page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl' })
        const style = t.view().renderer.getAttribute('turn-style')
        const before = __messages.filter(m => m.type === 'relocate').at(-1)?.fraction
        await reader.next()
        const after = await t.until(() => {
            const f = __messages.filter(m => m.type === 'relocate').at(-1)?.fraction
            return f > before ? f : null
        }, 'the next page')
        reader.setOptions({ pageTurn: 'slide' })
        return { style, moved: after > before }
    })
    assert.deepEqual(r, { style: 'curl', moved: true })
})

test("with the app's curl, a sideways drag is the app's and the page stays", async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const renderer = t.view().renderer
        const doc = t.doc(0)
        const touch = (x, y) => new Touch({ identifier: 1, target: doc.body, clientX: x, clientY: y })
        const send = (type, x, y) => doc.dispatchEvent(new TouchEvent(type, {
            bubbles: true,
            cancelable: true,
            touches: type === 'touchend' ? [] : [touch(x, y)],
            changedTouches: [touch(x, y)],
        }))
        const before = renderer.page
        const at = t.at()
        send('touchstart', 300, 400)
        for (const x of [290, 250, 200, 150]) {
            send('touchmove', x, 405)
            await t.sleep(16)
        }
        send('touchend', 150, 405)
        await t.sleep(300)
        const sent = t.since(at, 'curl')
        return {
            attributes: ['no-swipe', 'animated', 'turn-style'].map(a => renderer.hasAttribute(a)),
            phases: sent.map(m => m.phase),
            start: { forward: sent[0]?.forward, rtl: sent[0]?.rtl },
            flicked: sent.at(-1)?.v < 0,
            stayed: renderer.page === before,
        }
    })
    assert.deepEqual(r.attributes, [true, false, false], 'turns at once, drags left to the app')
    assert.deepEqual(r.phases, ['start', 'move', 'move', 'move', 'end'], 'a tap-sized move is not a drag')
    assert.deepEqual(r.start, { forward: true, rtl: false })
    assert.ok(r.flicked, 'its speed')
    assert.ok(r.stayed, 'the page turns only when the app asks')
})

test('turnNow turns at once and says whether there was a page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const fraction = () => __messages.filter(m => m.type === 'relocate').at(-1)?.fraction
        const before = fraction()
        const back = await reader.turnNow(false)
        const forward = await reader.turnNow(true)
        const after = await t.until(() => fraction() > before ? fraction() : null, 'the next page')
        const again = await reader.turnNow(false)
        return { back, forward, again, moved: after > before }
    })
    assert.deepEqual(r, { back: false, forward: true, again: true, moved: true })
})

test('turnNow says no when the paginator ignores the turn', async (page, assert) => {
    const r = await page.evaluate(async () => {
        // A slide holds the paginator's lock until it ends.
        reader.setOptions({ pageTurn: 'slide', nativeCurl: false })
        const sliding = reader.next()
        const ignored = await reader.turnNow(true)
        await sliding
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const turned = await reader.turnNow(true)
        return { ignored, turned }
    })
    assert.deepEqual(r, { ignored: false, turned: true })
})

test("with the app's curl, an edge tap asks the app to turn", async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const doc = t.doc(0)
        const at = t.at()
        await t.tap(doc, innerWidth - 10, 300)
        await t.sleep(100)
        return t.since(at)
            .filter(m => m.type === 'curl' || m.type === 'edgeTap')
            .map(m => m.type === 'curl' ? `${m.phase}:${m.forward}` : m.type)
    })
    assert.deepEqual(r, ['edgeTap', 'tap:true'])
})
