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

test('a place or annotation that no longer resolves still opens the book', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><p>Hi</p></body></html>' : null
        const types = async (position, annotations) => {
            const at = t.at()
            await reader.open({ sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'en',
                position, annotations })
            return t.since(at).map(m => m.type)
        }
        const stale = { id: 'bad', kind: 'highlight', cfi: '/4/2', index: 99 }
        return {
            place: await types({ cfi: '/4/2', index: 99 }, []),
            annotation: await types({ cfi: '/4/2/1:3', index: 0 }, [stale]),
        }
    })
    for (const m of [r.place, r.annotation]) {
        assert.ok(m.includes('opened'), m.join())
        assert.ok(!m.includes('failed'), m.join())
    }
})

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

test('a long run of Chinese gets the menu, a short one the card', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const p = doc.createElement('p')
        p.textContent = '天下大势分久必合合久必分周末七国分争并入于秦'
        doc.body.prepend(p)
        const at = t.at()
        t.select(doc, '天下大势分久必合合久必分周末七国分争')
        await t.until(() => !t.menu().hidden, 'the menu')
        await t.sleep(200)
        const long = t.since(at, 'lookup').length
        t.select(doc, '天下大势')
        const card = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        return { long, text: card.text }
    })
    assert.equal(r.long, 0)
    assert.equal(r.text, '天下大势')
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
    assert.ok(r < 400, `closed after ${r} ms`)
})

test('a selection that goes with no touch seen closes the card as soon', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        t.select(doc, 'coaches')
        await t.until(() => __messages.some(m => m.type === 'lookup'), 'the card')
        const at = t.at()
        doc.getSelection().removeAllRanges()
        const t0 = performance.now()
        await t.until(() => t.since(at, 'lookupClose').length, 'the card to close', 3000)
        return Math.round(performance.now() - t0)
    })
    assert.ok(r < 400, `closed after ${r} ms`)
})

test('a long press on another word keeps the card for it', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        t.select(doc, 'coaches')
        await t.until(() => __messages.some(m => m.type === 'lookup'), 'the card')
        const at = t.at()
        // The finger goes down, iOS clears the selection, and selects the
        // word under it once held.
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true }))
        doc.getSelection().removeAllRanges()
        await t.sleep(600)
        t.select(doc, 'London')
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the new word')
        doc.dispatchEvent(new TouchEvent('touchend', { bubbles: true }))
        await t.sleep(300)
        return { word: lookup.text, sent: t.since(at).map(m => m.type) }
    })
    assert.equal(r.word, 'London')
    assert.ok(!r.sent.includes('lookupClose'), r.sent.join())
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

test('a link jump says where it left, for the Back chip', async (page, assert) => {
    const r = await page.evaluate(async () => {
        await t.goToSection('2', 0)
        const doc = await t.until(() => t.doc(2), 'chapter three')
        await t.until(() => t.view().lastLocation?.section?.current === 2, 'its first page')
        const from = t.view().lastLocation
        const at = t.at()
        doc.querySelector('a[href]').click()
        const jumped = await t.until(() => t.since(at, 'jumped')[0], 'the jump')
        return { jumped, from: from.cfi, now: t.view().lastLocation.cfi }
    })
    assert.equal(r.jumped.cfi, r.from)
    assert.notEqual(r.now, r.from, 'the jump went somewhere')
})

test('scrolled, the text runs between the header and footer and fades at both ends', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', maxWidth: 200 })
        const renderer = t.view().renderer
        const box = renderer.shadowRoot.getElementById('container')
        await t.until(() => renderer.scrolled && t.doc(0) && box.scrollHeight > box.clientHeight * 2,
            'the scrolled layout')
        const rect = box.getBoundingClientRect()
        const frame = t.doc(0).defaultView.frameElement.getBoundingClientRect()
        const first = t.doc(0).body.firstElementChild.getBoundingClientRect().top + frame.top
        const before = box.scrollTop
        await t.view().next()
        let last = NaN
        await t.until(async () => {
            const now = box.scrollTop
            const settled = now === last && now !== before
            last = now
            await t.sleep(40)
            return settled
        }, 'the next page')
        const style = getComputedStyle(box)
        return {
            top: rect.top, bottom: innerHeight - rect.bottom, height: rect.height,
            mask: style.maskImage || style.webkitMaskImage, first, moved: box.scrollTop - before,
        }
    })
    await page.shot('scrolled')
    // The page's default insets: 44 above for the chapter's name, 40 below
    // for the progress line.
    assert.equal(r.top, 44)
    assert.equal(r.bottom, 40)
    assert.match(r.mask, /linear-gradient/)
    assert.ok(r.first >= 44 + 14, `the chapter's first line, at ${r.first}, is past the fade`)
    assert.ok(Math.abs(r.moved - (r.height - 28)) <= 2,
        `a page moves the text that shows whole: moved ${r.moved} of ${r.height}`)
})

test('a tap beside a narrow text column turns the page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', maxWidth: 200 })
        await t.until(() => t.doc(0)?.defaultView.frameElement.getBoundingClientRect().left > 100, 'the narrow column')
        const at = t.at()
        document.getElementById('book').dispatchEvent(new MouseEvent('click',
            { bubbles: true, cancelable: true, clientX: 8, clientY: 400 }))
        return t.until(() => t.since(at, 'edgeTap')[0], 'the tap')
    })
    assert.equal(r.type, 'edgeTap')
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

test('Copy keeps the paragraph breaks of a selection', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const from = t.select(doc, 'travellers')
        const to = t.select(doc, 'Nobody')
        const range = doc.createRange()
        range.setStart(from.startContainer, from.startOffset)
        range.setEnd(to.endContainer, to.endOffset)
        doc.getSelection().removeAllRanges()
        doc.getSelection().addRange(range)
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Copy')
        return t.since(at, 'copy')[0].text
    })
    assert.equal(r, 'travellers had reached Bath.\nNobody')
})

test('Copy joins the lines a paragraph is wrapped over in the source', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const dawn = doc.getElementById('dawn')
        dawn.textContent = 'The coaches left\n    London at dawn,\n    and by noon.'
        const range = doc.createRange()
        range.selectNodeContents(dawn)
        doc.getSelection().removeAllRanges()
        doc.getSelection().addRange(range)
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Copy')
        return t.since(at, 'copy')[0].text
    })
    assert.equal(r, 'The coaches left London at dawn, and by noon.')
})

test('a highlight longer than a thousand characters is kept whole', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        const doc = t.doc(0)
        const first = doc.getElementById('long'), last = doc.getElementById('runon')
        const range = doc.createRange()
        range.setStartBefore(first)
        range.setEndAfter(last)
        doc.getSelection().removeAllRanges()
        doc.getSelection().addRange(range)
        await t.until(() => !t.menu().hidden, 'the menu')
        const at = t.at()
        t.press('Highlight')
        const a = await t.until(() => t.since(at, 'annotation')[0]?.annotation, 'the highlight')
        return { stored: a.text.length, whole: range.toString().replace(/\s+/g, ' ').trim().length }
    })
    assert.ok(r.whole > 1000, 'the test paragraph is long')
    assert.equal(r.stored, r.whole)
})

test('a word with soft hyphens is looked up without them', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const dawn = doc.getElementById('dawn')
        dawn.textContent = dawn.textContent.replace('coaches', 'co­a​ches')
        const at = t.at()
        t.select(doc, 'co­a​ches')
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        return { text: lookup.text, context: lookup.context }
    })
    assert.equal(r.text, 'coaches')
    assert.match(r.context, /^The coaches left London at dawn/)
})

test('a second finger ends the app curl drag, and lifting the first does nothing more', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const doc = t.doc(0)
        const touch = (id, x, y) => new Touch({ identifier: id, target: doc.body, clientX: x, clientY: y })
        const send = (type, touches, changed) => doc.dispatchEvent(new TouchEvent(type, {
            bubbles: true, cancelable: true, touches, changedTouches: changed ?? touches,
        }))
        const at = t.at()
        send('touchstart', [touch(1, 300, 400)])
        for (const x of [290, 250, 200]) {
            send('touchmove', [touch(1, x, 405)])
            await t.sleep(16)
        }
        send('touchstart', [touch(1, 200, 405), touch(2, 100, 300)], [touch(2, 100, 300)])
        send('touchmove', [touch(1, 150, 405), touch(2, 100, 300)])
        send('touchend', [], [touch(1, 150, 405)])
        await t.sleep(100)
        return t.since(at, 'curl').map(m => m.phase)
    })
    assert.deepEqual(r, ['start', 'move', 'move', 'cancel'])
})

test('a link that goes nowhere does not set the Back chip', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        doc.body.insertAdjacentHTML('beforeend', '<a id="dead" href="missing.xhtml">Nowhere</a>')
        const at = t.at()
        doc.getElementById('dead').click()
        await t.sleep(400)
        return t.since(at).map(m => m.type)
    })
    assert.ok(!r.includes('jumped'), r.join())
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

test('a word in a footnote card can be looked up, but not highlighted', async (page, assert) => {
    const r = await page.evaluate(async () => {
        t.doc(0).querySelector('#r1').click()
        const noteDoc = () => document.querySelector('#note foliate-view')?.renderer?.getContents()[0]?.doc
        await t.until(() => __messages.some(m => m.type === 'footnote' && m.open) && noteDoc(), 'the note')
        // The note's own scroll to its anchor sets a selection of its own.
        await t.sleep(300)
        const at = t.at()
        t.select(noteDoc(), 'ended')
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        await t.until(() => !t.menu().hidden, 'the menu')
        return { lookup, buttons: t.buttons() }
    })
    assert.equal(r.lookup.text, 'ended')
    assert.match(r.lookup.context, /^The war had ended a year before/)
    assert.equal(r.lookup.cfi, null)
    assert.deepEqual(r.buttons, ['Copy', 'Look up', 'Translate'])
})

test('time left in the chapter runs to the next contents item, not the file', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/merged.epub' })
        await t.until(() => t.since(at, 'opened')[0], 'the book')
        const here = await t.until(() => t.since(at, 'relocate').at(-1), 'the page')
        const sections = t.view().getSectionFractions()
        const want = here.time.total * (sections[2] - here.fraction) / (1 - here.fraction)
        return { chapter: here.time.section, want, ofSection: here.time.total * (sections[1] - here.fraction) / (1 - here.fraction) }
    })
    assert.ok(Math.abs(r.chapter - r.want) < 1e-6, `${r.chapter} is not ${r.want}`)
    assert.ok(r.chapter > r.ofSection, 'longer than the file')
})

test("a highlight the app takes back is erased, and drawn again when it returns", async (page, assert) => {
    const a = await highlightIn(page, 'coaches')
    const r = await page.evaluate(async a => {
        const overlay = () => t.contents().find(c => c.index === 0).overlayer.element
        const drawn = () => !!overlay().querySelector('g[fill="#ffd60a"]')
        await t.until(drawn, 'the highlight')
        reader.removeAnnotation(a.id)
        const erased = await t.until(() => !drawn(), 'the highlight to go').then(() => true)
        reader.addAnnotation(a)
        await t.until(drawn, 'the highlight back')
        return { erased, back: true }
    }, a)
    assert.deepEqual(r, { erased: true, back: true })
})

test('a search sends each chapter its hits, then says it is done', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.search('coaches')
        const hits = t.since(at, 'searchResults')
        return { hits: hits.map(m => [m.index, m.items.length]), done: t.since(at, 'searchDone').map(m => m.query) }
    })
    assert.deepEqual(r.hits, [[0, 3]])
    assert.deepEqual(r.done, ['coaches'])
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

test("a book's dark box keeps readable text in a light theme", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><body><p id="plain">Plain.</p>
            <div style="background:#222;color:#eee"><p id="boxed">Boxed <a href="http://x.test/">link</a>.</p></div>
            </body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const doc = await t.until(() => t.doc(0)?.getElementById('boxed') && t.doc(0), 'the chapter')
        const color = id => doc.defaultView.getComputedStyle(doc.querySelector(id)).color
        return { plain: color('#plain'), boxed: color('#boxed'), link: color('#boxed a') }
    })
    assert.equal(r.plain, 'rgb(28, 28, 30)')
    assert.equal(r.boxed, 'rgb(242, 242, 242)')
    assert.equal(r.link, 'rgb(138, 180, 255)')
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

test('a bookmark removed or restored by the app updates the page at once', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const point = doc.createRange()
        point.setStart(doc.querySelector('#dawn').firstChild, 5)
        const mark = { id: 'b1', kind: 'bookmark', cfi: t.view().getCFI(0, point), index: 0, text: '', created: 1, updated: 1 }
        const shown = () => __messages.filter(m => m.type === 'relocate').at(-1)?.bookmark
        reader.addAnnotation(mark)
        const added = shown()
        reader.removeAnnotation('b1')
        const removed = shown()
        reader.addAnnotation(mark)
        return { added, removed, restored: shown() }
    })
    assert.deepEqual(r, { added: 'b1', removed: null, restored: 'b1' })
})

test('two bookmarks on one page are both removed by the ribbon', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        for (const [id, at] of [['b1', 5], ['b2', 9]]) {
            const point = doc.createRange()
            point.setStart(doc.querySelector('#war').firstChild, at)
            reader.addAnnotation({ id, kind: 'bookmark', cfi: t.view().getCFI(0, point), index: 0, text: '', created: 1, updated: 1 })
        }
        const mark = () => __messages.filter(m => m.type === 'relocate').at(-1)?.bookmark
        const before = mark()
        reader.toggleBookmark()
        const deleted = __messages.filter(m => m.type === 'annotation' && m.op === 'delete').map(m => m.annotation.id)
        return { before: !!before, deleted: deleted.sort(), after: mark() }
    })
    assert.deepEqual(r, { before: true, deleted: ['b1', 'b2'], after: null })
})

test('the selection menu is placed the same wherever the last one was', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const spot = async () => {
            t.select(t.doc(0), 'coaches')
            await t.until(() => !t.menu().hidden, 'the menu')
            const { left, top } = t.menu().style
            reader.hideMenu()
            return { left, top }
        }
        const fresh = await spot()
        t.menu().style.left = '280px'
        return { fresh, again: await spot() }
    })
    assert.deepEqual(r.again, r.fresh)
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
        await t.goToSection('2', 0)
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

test('a highlight in a chapter not yet loaded is drawn when the chapter loads', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const rects = index => t.contents().find(c => c.index === index)?.overlayer?.element
            .querySelectorAll('g[fill="#ffd60a"]').length
        // Chapter three's first words, by a CFI built against the open book.
        const cfi = 'epubcfi(/6/6!/4/4,/1:0,/1:4)'
        reader.addAnnotation({ id: 'h3', kind: 'highlight', cfi, index: 2, sectionId: 'c3',
            text: 'Back', color: 'yellow', underline: false, note: '', created: 1, updated: 1 })
        const before = rects(2)
        await t.goToSection('c3', 0)
        const drawn = await t.until(() => rects(2), 'the highlight', 3000).catch(() => 0)
        return { before, drawn }
    })
    assert.equal(r.before, undefined, 'chapter three was not loaded yet')
    assert.ok(r.drawn > 0, 'the highlight is drawn')
})

test("turning \"Book's design\" off replaces the book's font, line height and indent", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const style = doc.createElement('style')
        style.textContent = 'body { font-family: Courier; line-height: 1.1 } p { text-indent: 3em }'
        doc.head.append(style)
        const p = doc.getElementById('dawn')
        const look = () => {
            const s = doc.defaultView.getComputedStyle(p)
            return { font: s.fontFamily, line: s.lineHeight, indent: s.textIndent }
        }
        const book = look()
        reader.setOptions({ publisherStyles: false })
        await t.sleep(100)
        return { book, plain: look() }
    })
    assert.match(r.book.font, /Courier/)
    assert.match(r.plain.font, /Georgia/)
    assert.notEqual(r.plain.line, r.book.line)
    assert.equal(r.plain.indent, '0px')
})

test('a fixed-layout book opens, and a selection in it can be highlighted', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/fixed.epub', options: { publisherStyles: false } })
        reader.setOptions({ fontSize: 120 })
        const opened = await t.until(() => t.since(at, 'opened')[0], 'the book')
        const page = await t.until(() => t.contents().find(c => c.index === 0), 'the page')
        t.select(page.doc, 'travellers')
        await t.until(() => !t.menu().hidden, 'the menu')
        t.press('Highlight')
        const drawn = await t.until(() => page.overlayer.element.querySelector('g[fill="#ffd60a"]'),
            'the highlight', 2000).catch(() => null)
        return { fixed: opened.fixedLayout, failed: t.since(at, 'failed'), drawn: !!drawn }
    })
    assert.deepEqual(r, { fixed: true, failed: [], drawn: true })
})
