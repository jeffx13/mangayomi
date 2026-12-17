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

test('turns report that one reads on, and jumps do not', async (page, assert) => {
    // What BookReaderState._reading holds.
    const reading = ['page', 'scroll', 'snap']
    for (const options of [{ view: 'paginated' }, { view: 'scrolled' }]) {
        const r = await page.evaluate(async options => {
            reader.setOptions(options)
            const reasons = async move => {
                const at = t.at()
                await move()
                // A scroll that settles is reported 250 ms later.
                await t.sleep(400)
                return t.since(at, 'relocate').map(m => m.reason)
            }
            const jumps = [
                ...await reasons(() => reader.goToFraction(1)),
                ...await reasons(() => reader.goToFraction(0.2)),
                ...await reasons(() => reader.goTo(1)),
            ]
            // Into the chapter before, and back.
            return { jumps, turns: [await reasons(() => reader.prev()), await reasons(() => reader.next())] }
        }, options)
        const told = `${JSON.stringify(options)}: ${JSON.stringify(r)}`
        assert.ok(r.jumps.length >= 3 && !r.jumps.some(x => reading.includes(x)), told)
        for (const turn of r.turns) assert.ok(turn.some(x => reading.includes(x)), told)
    }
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
    assert.deepEqual(r.buttons, ['Copy', 'Highlight'], 'the card is the look-up')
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
        reader.setOptions({ instantLookup: false })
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
            sent: t.since(at).map(m => `${m.type}:${m.text}`),
            added: marks() - before,
        }
    })
    assert.deepEqual(r.sent, ['lookup:coaches'])
    assert.equal(r.added, 1, 'the looked-up word is marked')
})

test('a finger on the menu acts as it lifts, though its touch took the selection', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        t.select(doc, 'left London at')
        await t.until(() => !t.menu().hidden, 'the menu')
        const copy = t.menu().querySelector('button')
        const { left, top } = copy.getBoundingClientRect()
        const finger = (type, y) => copy.dispatchEvent(new TouchEvent(type, {
            bubbles: true, cancelable: true,
            changedTouches: [new Touch({ identifier: 1, target: copy, clientX: left + 8, clientY: y })],
        }))
        const at = t.at()
        finger('touchstart', top + 8)
        finger('touchmove', top + 200)
        finger('touchend', top + 200)
        const slidOff = t.since(at).length
        const passedOn = finger('touchstart', top + 8)
        doc.getSelection().removeAllRanges()
        await t.sleep(300)
        finger('touchend', top + 8)
        return { slidOff, passedOn, sent: t.since(at).map(m => `${m.type}:${m.text}`) }
    })
    assert.deepEqual(r, { slidOff: 0, passedOn: false, sent: ['copy:left London at'] })
})

test("the menu leaves room for iOS's selection handles, and keeps off the card", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        /** The menu's place by the word at [y]: how far over it, or under. */
        const by = async (y, options) => {
            reader.setOptions(options)
            const frame = doc.defaultView.frameElement.getBoundingClientRect()
            const { startContainer: node, startOffset: at } =
                doc.caretRangeFromPoint(innerWidth / 2 - frame.left, y - frame.top)
            const from = node.data.lastIndexOf(' ', at) + 1
            const range = doc.createRange()
            range.setStart(node, from)
            range.setEnd(node, from + /^\w+/.exec(node.data.slice(from))[0].length)
            const sel = doc.getSelection()
            sel.removeAllRanges()
            sel.addRange(range)
            await t.until(() => !t.menu().hidden, 'the menu')
            const word = range.getBoundingClientRect(), menu = t.menu().getBoundingClientRect()
            const over = Math.round(word.top + frame.top - menu.bottom)
            sel.removeAllRanges()
            await t.until(() => t.menu().hidden, 'the menu to go')
            await t.sleep(300)
            return over
        }
        return {
            upper: await by(300, {}),
            lower: await by(600, {}),
            lowerCardBelow: await by(600, { lookupEdge: 'bottom' }),
            lowerNoCard: await by(600, { instantLookup: false }),
        }
    })
    assert.equal(r.upper, 24)
    assert.ok(r.lower < -24, 'under the word, with the card at the top')
    assert.equal(r.lowerCardBelow, 24)
    assert.equal(r.lowerNoCard, 24)
})

test('a passage gets Translate, and punctuation neither that nor Look up', async (page, assert) => {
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
        const phrase = await menuFor('left London at')
        const at = t.at()
        const comma = await menuFor(', ')
        return { passage, phrase, comma, sent: t.since(at).map(m => m.type).filter(m => m !== 'relocate') }
    })
    assert.deepEqual(r.passage, ['Copy', 'Translate', 'Highlight'])
    assert.deepEqual(r.phrase, ['Copy', 'Look up', 'Highlight'])
    assert.deepEqual(r.comma, ['Copy', 'Highlight'])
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

test('a tap opens a picture, and a pinch carries it into the viewer', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const canvas = document.createElement('canvas')
        Object.assign(canvas, { width: 400, height: 200 })
        canvas.getContext('2d').fillRect(0, 0, 400, 200)
        doc.body.insertAdjacentHTML('afterbegin', '<p><img id="pic" width="200" height="100"></p>')
        const img = doc.getElementById('pic')
        img.src = canvas.toDataURL()
        await img.decode()
        await t.sleep(100)
        const box = img.getBoundingClientRect()
        const frame = doc.defaultView.frameElement.getBoundingClientRect()
        const mid = { x: box.left + 100, y: box.top + 50 }
        const touches = apart => [-1, 1].map(side => new Touch({
            identifier: side + 1, target: img, clientX: mid.x + side * apart / 2, clientY: mid.y,
        }))
        const send = (type, points) => img.dispatchEvent(new TouchEvent(type, {
            bubbles: true, cancelable: true, touches: points, changedTouches: points,
        }))
        const pinch = async to => {
            const at = t.at()
            send('touchstart', touches(80))
            await t.sleep(50)
            const moved = !send('touchmove', touches(to))
            const copy = document.querySelector('#picture img').getBoundingClientRect()
            const hidden = img.style.visibility
            send('touchend', [])
            await t.sleep(700)
            return {
                moved, hidden, width: copy.width, middle: copy.left + copy.width / 2 - frame.left,
                left: !!document.querySelector('#picture'), after: img.style.visibility,
                sent: t.since(at).filter(m => m.type !== 'stall').map(({ type, at: place }) => ({ type, place })),
            }
        }
        const small = await pinch(84)
        const wide = await pinch(240)
        const tapMiddle = async () => {
            const at = t.at()
            img.dispatchEvent(new MouseEvent('click', {
                bubbles: true, clientX: innerWidth / 2 - frame.left, clientY: mid.y,
            }))
            return t.until(() => t.since(at).find(m => m.type === 'image' || m.type === 'chrome'), 'an answer')
        }
        const tapped = await tapMiddle()
        // As tall as the page, it is the page: its tap shows the bars, where
        // two fingers can open it.
        img.style.cssText = `width: ${innerWidth * 0.9}px; height: ${innerHeight * 0.8}px; max-height: none`
        const fingers = value => Object.defineProperty(navigator, 'maxTouchPoints', { value, configurable: true })
        fingers(0)
        const clicked = (await tapMiddle()).type
        fingers(5)
        const full = (await tapMiddle()).type
        return {
            mid, width: innerWidth, height: innerHeight, small, wide, clicked, full,
            tapped: { ...tapped, data: !!tapped.data },
        }
    })
    // A tap opens it whole.
    assert.deepEqual(r.tapped, { type: 'image', data: true })
    assert.deepEqual([r.clicked, r.full], ['image', 'chrome'])
    // Barely moved: back where it was, and nothing opened.
    assert.deepEqual(r.small.sent.map(m => m.type), ['pinch', 'pinch'])
    // Three times as wide, around the fingers; the page itself stayed.
    assert.ok(r.wide.moved)
    assert.equal(r.wide.hidden, 'hidden')
    assert.ok(Math.abs(r.wide.width - 600) < 1, `${r.wide.width}`)
    assert.ok(Math.abs(r.wide.middle - r.mid.x) < 1, `${r.wide.middle}`)
    assert.deepEqual(r.wide.sent.map(m => m.type), ['pinch', 'image', 'pinch'])
    const { scale, x, y } = r.wide.sent[1].place
    // 400 pixels shown 600 wide, and centered up and down, being less tall
    // than the page.
    assert.ok(Math.abs(scale - 1.5) < 0.01, `${scale}`)
    assert.ok(Math.abs(y - r.height / 2) < 1, `${y}`)
    // No gap along either side.
    assert.ok(x - 300 <= 0.5 && x + 300 >= r.width - 0.5, `${x}`)
    for (const { left, after } of [r.small, r.wide]) assert.deepEqual([left, after], [false, ''])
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
    assert.deepEqual(r.buttons, ['Copy'])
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

test("a page says where it starts, to compare with the contents' marks", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const arrive = async (index, go) => {
            const at = t.at()
            await go()
            await t.until(() => t.since(at, 'relocate').some(m => m.index === index), 'the page')
            await t.sleep(150)
            return t.since(at, 'relocate').filter(m => m.index === index).at(-1)
        }
        const out = {}
        const ticks = t.since(0, 'opened')[0].ticks.map(x => x.f)
        out.ticks = ticks
        out.last = await arrive(0, () => t.goToSection('c1', 1))
        out.first = await arrive(1, () => t.goToSection('c2'))

        const chapter = `<!DOCTYPE html><html><body>${`<p>${'word '.repeat(60)}</p>`.repeat(300)}</body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        const at = t.at()
        await reader.open({
            sections: Array.from({ length: 3000 }, (_, i) => ({ title: `Chapter ${i}` })),
            title: 'Web', language: 'en', position: { section: '1500', fraction: 0.73 },
        })
        const opened = await t.until(() => t.since(at, 'opened')[0], 'the web novel')
        const here = await t.until(() => t.since(at, 'relocate').find(m => m.index === 1500), 'the page')
        out.web = { here, from: opened.ticks[1500].f, to: opened.ticks[1501].f }

        const fixedAt = t.at()
        await reader.open({ url: '/book/fixed.epub' })
        const fixed = await t.until(() => t.since(fixedAt, 'opened')[0], 'the fixed book')
        out.fixed = await arrive(1, () => t.goToSection('c2'))
        out.fixedTick = fixed.ticks[1].f
        return out
    })
    const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-12, `${a} is not ${b}`)
    near(r.first.start, r.ticks[1])
    assert.ok(r.last.start < r.ticks[1] && r.last.start >= r.ticks[0], `${r.last.start} on the last page of One`)
    assert.ok(r.last.fraction - r.last.start > 0 && r.last.fraction - r.last.start < 0.3)
    assert.ok(r.last.fraction <= r.ticks[1] + 1e-9)
    const { here, from, to } = r.web
    assert.ok(here.sectionFraction > 0.3, `on page at ${here.sectionFraction}`)
    assert.ok(here.start >= from - 1e-12, `${here.start} is before its chapter's mark ${from}`)
    assert.ok(here.start < to)
    near(here.start, from + here.sectionFraction * (to - from))
    near(r.fixed.start, r.fixedTick)
})

test('contents items in one file are placed by where they are in it', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/anchors.epub' })
        const opened = await t.until(() => t.since(at, 'opened')[0], 'the book')
        const ticksAt = await t.until(() => t.since(at).findIndex(m => m.type === 'ticks') + 1, 'the places')
        const placed = t.since(at, 'ticks')[0]
        const again = await t.until(() => t.since(at).slice(ticksAt).find(m => m.type === 'relocate'), 'the page again')
        await t.sleep(200)
        const doc = t.doc(0) ?? await t.until(() => t.doc(0), 'the chapter')
        const text = el => {
            const range = doc.createRange()
            range.setStart(doc.body, 0)
            range.setEndBefore(el)
            return range.toString().length
        }
        const total = doc.body.textContent.length
        const share = id => text(doc.getElementById(id)) / total
        const goAt = t.at()
        await reader.goTo('c1.xhtml#b')
        const two = await t.until(() => t.since(goAt, 'relocate').at(-1)?.toc?.label === 'Two'
            && t.since(goAt, 'relocate').at(-1), 'chapter Two')
        const renderer = t.view().renderer
        return {
            opened: opened.ticks, placed: placed.ticks, count: t.since(at, 'ticks').length, again,
            shares: { b: share('b'), c: share('c') }, two,
            pages: renderer.pages, page: renderer.page,
        }
    })
    assert.ok(r.opened.every(x => x.f < 1e-9), 'all at the file start')
    assert.equal(r.count, 1)
    assert.deepEqual(r.placed.map(x => x.label), ['One', 'Two', 'Three'])
    assert.deepEqual(r.placed.map(x => x.depth), [0, 0, 1])
    assert.deepEqual(r.placed.map(x => x.href.split('#')[1]), ['a', 'b', 'c'])
    const [one, two, three] = r.placed.map(x => x.f)
    assert.ok(Math.abs(one) < 1e-9)
    assert.ok(Math.abs(two - r.shares.b) < 0.01, `${two} is not ${r.shares.b}`)
    assert.ok(Math.abs(three - r.shares.c) < 0.01, `${three} is not ${r.shares.c}`)
    // The page that was there before the places is told what is left again,
    // as no turn of the page.
    assert.equal(r.again.reason, 'refresh')
    assert.ok(r.again.time.section < r.again.time.total - 1e-6, 'the time left runs to the end of the file')
    // Chapter Two's time and pages run to Three, not to the end of the file.
    const { time, fraction, pagesLeft } = r.two
    const want = time.total * (three - fraction) / (1 - fraction)
    assert.ok(Math.abs(time.section - want) < 1e-6, `${time.section} min, not ${want}`)
    assert.ok(time.section < time.total)
    assert.equal(pagesLeft, Math.max(0, Math.round(three * r.pages) - r.page - 1))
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


test('a web highlight whose words moved follows them, and one whose words are gone is not drawn', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = body => `<!DOCTYPE html><html><body>${body}</body></html>`
        const v1 = chapter('<p>He opened the door slowly.</p><p>Nobody was there at all.</p><p>The rain fell.</p>')
        const v2 = chapter('<p>Translator note: this chapter is long.</p><p>He opened the door slowly.</p>'
            + '<p>Nobody was there at all.</p><p>The rain fell.</p>')
        const v3 = chapter('<p>Somebody else was there.</p>')
        const v4 = chapter('<p>Nobody was there at all.</p>')
        const open = async (html, annotations = []) => {
            globalThis.__answer = m => m.type === 'section' ? html : null
            reader.setOptions({ instantLookup: false })
            await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en', annotations })
            return t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild), 'the chapter')
        }
        const centre = (doc, text) => {
            const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT)
            for (let n; (n = walker.nextNode());) {
                const i = n.data.indexOf(text)
                if (i < 0) continue
                const range = doc.createRange()
                range.setStart(n, i)
                range.setEnd(n, i + text.length)
                const rect = range.getClientRects()[0]
                return { x: rect.left + rect.width / 2, y: rect.top + rect.height / 2 }
            }
        }
        let content = await open(v1)
        t.select(content.doc, 'Nobody was')
        await t.until(() => !t.menu().hidden, 'the menu')
        let at = t.at()
        t.press('Highlight')
        const a = JSON.parse(JSON.stringify(await t.until(() => t.since(at, 'annotation')[0]?.annotation, 'the highlight')))

        at = t.at()
        content = await open(v2, [{ ...a }])
        const update = await t.until(() => t.since(at, 'annotation')[0], 'the update')
        const there = () => content.overlayer.hitTest(centre(content.doc, 'Nobody was'))[0]
        await t.until(there, 'the mark')
        await t.sleep(300)
        const moved = {
            op: update.op, text: update.annotation.text, cfi: update.annotation.cfi !== a.cfi,
            updates: t.since(at, 'annotation').length,
            onWords: !!there(), onOther: !!content.overlayer.hitTest(centre(content.doc, 'He opened the'))[0],
        }

        // Cut above them: the place the words had is past the chapter's end.
        at = t.at()
        content = await open(v4, [{ ...update.annotation }])
        const back = await t.until(there, 'the mark after a cut', 3000).then(() => t.since(at, 'annotation').length, () => null)

        at = t.at()
        content = await open(v3, [{ ...a }])
        await t.sleep(500)
        return { moved, back, gone: { messages: t.since(at, 'annotation').length, marks: content.overlayer.element.querySelectorAll('g').length } }
    })
    assert.deepEqual(r.moved, { op: 'update', text: 'Nobody was', cfi: true, updates: 1, onWords: true, onOther: false })
    assert.equal(r.back, 1, 'a mark whose place is gone follows its words')
    assert.deepEqual(r.gone, { messages: 0, marks: 0 })
})

test('a hundred web highlights in place are drawn without searching the chapter', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const CFI = await import('./foliate/epubcfi.js')
        const words = Array.from({ length: 100 }, (_, i) => `word${i}`)
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>${words.join(' ')}</p></body></html>` : null
        const open = async annotations => {
            await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en', annotations })
            return t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild), 'the chapter')
        }
        const { doc } = await open([])
        const text = doc.querySelector('p').firstChild
        const annotations = words.map((word, i) => {
            const range = doc.createRange()
            // The first "word1" is word1 itself, not word10.
            range.setStart(text, text.data.indexOf(word))
            range.setEnd(text, text.data.indexOf(word) + word.length)
            return { id: `h${i}`, kind: 'highlight', cfi: CFI.fromRange(range), index: 0, sectionId: '0', text: word,
                color: 'yellow', underline: false, note: '', created: 1, updated: 1 }
        })
        const at = t.at()
        const before = reader.ttsStats().indexes
        const content = await open(annotations)
        const drawn = await t.until(() => content.overlayer.element.querySelectorAll('g[fill="#ffd60a"]').length === 100,
            'a hundred marks').catch(() => false)
        return { drawn, indexes: reader.ttsStats().indexes - before, updates: t.since(at, 'annotation').length }
    })
    assert.deepEqual(r, { drawn: true, indexes: 0, updates: 0 })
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

test('a space stands between paragraphs in a search excerpt and in a highlight, with none in the HTML', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        const doc = await t.openChapter('<h1>Chapter 0</h1><p>He opened the door slowly.</p>'
            + '<p>Nobody was there at all.</p><p>The rain fell.<br>It <i>fell</i> on.</p>')
        const at = t.at()
        await reader.search('Nobody', true)
        const excerpt = t.since(at, 'searchResults')[0].items[0].excerpt
        reader.setOptions({ instantLookup: false })
        const [first, second] = [...doc.querySelectorAll('p')].map(p => p.firstChild)
        const range = doc.createRange()
        range.setStart(first, 'He opened the door '.length)
        range.setEnd(second, 'Nobody'.length)
        const sel = doc.getSelection()
        sel.removeAllRanges()
        sel.addRange(range)
        await t.until(() => !t.menu().hidden, 'the menu')
        const sent = t.at()
        t.press('Highlight')
        const saved = await t.until(() => t.since(sent, 'annotation')[0]?.annotation, 'the highlight')
        return { excerpt, text: saved.text }
    })
    assert.equal(r.excerpt.pre, 'Chapter 0 He opened the door slowly. ')
    assert.equal(r.excerpt.post, ' was there at all. The rain fell. It fell on.')
    assert.equal(r.text, 'slowly. Nobody')
})

test('the search hit the bar is on is drawn stronger, and stays so when its chapter loads again', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}: coaches, and more coaches.</p></body></html>` : null
        await reader.open({ sections: Array.from({ length: 5 }, (_, i) => ({ title: `${i}` })), title: 'Web', language: 'en' })
        await t.until(() => t.doc(0), 'the chapter')
        const at = t.at()
        await reader.search('coaches', true)
        const items = t.since(at, 'searchResults').find(m => m.index === 0).items
        const marks = () => [...t.contents().find(c => c.index === 0).overlayer.element.children].filter(g => g.localName === 'g')
        const strong = () => marks().filter(g => g.querySelector('[stroke-width="3"]')).length
        const before = { marks: marks().length, strong: strong() }
        await reader.showHit(items[1].cfi)
        const shown = { marks: marks().length, strong: strong() }
        const first = t.doc(0)
        await t.goToSection('4', 0)
        await t.until(() => !t.doc(0), 'the first chapter to unload')
        await t.goToSection('0', 0)
        await t.until(() => t.doc(0) && marks().length === 2, 'the first chapter again')
        const again = { reloaded: t.doc(0) !== first, strong: strong() }
        reader.clearSearch()
        await t.sleep(100)
        return { before, shown, again, cleared: marks().length }
    })
    assert.deepEqual(r.before, { marks: 2, strong: 0 })
    assert.deepEqual(r.shown, { marks: 2, strong: 1 })
    assert.deepEqual(r.again, { reloaded: true, strong: 1 })
    assert.equal(r.cleared, 0)
})

test('search marks take the theme link colour, in light and black', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const strokes = () => page.evaluate(() => [...t.contents().find(c => c.index === 0).overlayer.element.querySelectorAll('[stroke]')]
        .map(g => g.getAttribute('stroke')))
    const hit = await page.evaluate(async () => {
        await t.openChapter(`<h1>Chapter One</h1><p>The coaches left London at dawn, and by noon the coaches
            had reached Bath. Nobody on the road spoke of the war, though the coaches were full.</p>`)
        const at = t.at()
        await reader.search('coaches')
        const { cfi } = t.since(at, 'searchResults')[0].items[1]
        await reader.showHit(cfi)
        await t.sleep(100)
    })
    assert.deepEqual(await strokes(), ['#1a64c8', '#1a64c8', '#1a64c8'])
    await page.shot('search-hit-light')
    await page.evaluate(async () => {
        reader.setOptions({ theme: { bg: '#000000', fg: '#e5e5e7', link: '#6ea8ff', dark: true } })
        await t.sleep(300)
    })
    assert.deepEqual(await strokes(), ['#6ea8ff', '#6ea8ff', '#6ea8ff'])
    await page.shot('search-hit-black')
})

test('a web novel and a book open with every option changed', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}.</p></body></html>` : null
        const options = {
            font: 'Georgia, serif', fontSize: 130, lineHeight: 1.8, margin: 12, maxWidth: 0,
            justify: false, hyphenate: false, letterSpacing: 0.02, wordSpacing: 0.05,
            paragraphs: 'indent', bold: true, publisherStyles: false, view: 'scrolled',
            continuous: false, pageTurn: 'curl', nativeCurl: true, reducedMotion: true,
            taps: 'forward', spread: 'off', horizontal: true, lineGuide: true,
            instantLookup: false, highlightColor: 'blue', highlightUnderline: true,
            insets: { top: 59, bottom: 34, left: 8, right: 8 }, labels: { copy: 'Copier' },
        }
        const said = async (book, theme) => {
            const at = t.at()
            await reader.open({ ...book, options: { ...options, theme } })
            return t.since(at).filter(m => /opened|failed|error/.test(m.type)).map(m => m.message ?? m.type)
        }
        const web = { sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'en' }
        return {
            night: await said(web, { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true }),
            paper: await said({ url: '/book/test.epub' }, { bg: '#f8f1e3', fg: '#4f321c', link: '#8a5a2b', dark: false }),
        }
    })
    assert.deepEqual(r, { night: ['opened'], paper: ['opened'] })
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

/** Gives the page `t.slowBook(titles, answers)`, which opens a web book
 * whose chapter i answers with `answers(i, body)` (a promise of its text, or
 * nothing for the usual), and `t.mark()`, the loading mark's text if shown. */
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
        await t.sleep(400)
        while (waiting.length) {
            waiting.pop()()
            await t.sleep(200)
        }
        await t.sleep(400)
        return { moved: start - top(), index: here().index, reason: here().reason, at: here().sectionFraction }
    })
    assert.ok(Math.abs(r.moved - 300) < 2, `went back ${300 - r.moved} px`)
    assert.deepEqual([r.index, r.reason], [2, 'scroll'])
    assert.ok(r.at > 0, 'the new place was not told')
})

test('a quick fetch of the next chapter shows no mark', async (page, assert) => {
    await page.evaluate(slowHelpers)
    const r = await page.evaluate(async () => {
        const at = await t.slowBook(['One', 'Two'], (i, body) => i === 1
            ? new Promise(r => setTimeout(() => r(body(1)), 250)) : null)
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
        const turned = await Promise.race([reader.turnNow(true), t.sleep(2000).then(() => 'still held')])
        const mark = t.mark()
        open()
        await t.until(() => t.since(at, 'relocate').some(m => m.index === 1), 'chapter two', 2000)
        await t.sleep(50)
        return { turned, mark, after: t.mark() }
    })
    assert.deepEqual(r, { turned: false, mark: 'Two', after: null })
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

test("a book's dark box keeps readable text in a light theme", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><body><p id="plain">Plain.</p>
            <div style="background:#222;color:#eee"><p id="boxed">Boxed <a href="http://x.test/">link</a>.</p></div>
            <p id="ribbon" style="background-image:url(data:,ribbon);color:#fff">White on a picture.</p>
            <p id="paper" style="background-image:url(data:,paper)">Dark on a picture.</p>
            </body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const doc = await t.until(() => t.doc(0)?.getElementById('boxed') && t.doc(0), 'the chapter')
        const style = id => doc.defaultView.getComputedStyle(doc.querySelector(id))
        const color = id => style(id).color
        const light = { plain: color('#plain'), boxed: color('#boxed'), link: color('#boxed a'), ribbon: color('#ribbon'), paper: color('#paper') }
        reader.setOptions({ theme: { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true } })
        const dark = { ribbon: style('#ribbon').backgroundImage, paper: style('#paper').backgroundImage, text: color('#paper') }
        return { ...light, dark }
    })
    assert.equal(r.plain, 'rgb(28, 28, 30)')
    assert.equal(r.boxed, 'rgb(242, 242, 242)')
    assert.equal(r.link, 'rgb(138, 180, 255)')
    assert.equal(r.ribbon, 'rgb(242, 242, 242)', "a picture's light text stays light")
    assert.equal(r.paper, 'rgb(28, 28, 30)')
    assert.deepEqual(r.dark, { ribbon: 'url("data:,ribbon")', paper: 'none', text: 'rgb(208, 208, 208)' },
        'and a picture for dark text goes in a dark theme')
})

test('a Chinese book takes the font for Chinese books, another the other', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><p>字</p></body></html>' : null
        const fonts = async (title, language, fontZh) => {
            const at = t.at()
            await reader.open({ sections: [{ title: 'One' }], title, language, options: { font: 'Georgia', fontZh } })
            const { chinese } = await t.until(() => t.since(at, 'opened')[0], 'the book')
            const doc = await t.until(() => t.doc(0)?.querySelector('p') && t.doc(0), 'the chapter')
            return { chinese, family: getComputedStyle(doc.querySelector('p')).fontFamily,
                names: [...doc.fonts].some(f => /楷体_GB2312/.test(f.family)) }
        }
        return [await fonts('明朝那些事', 'en', 'song'), await fonts('明朝那些事', 'zh', 'original'),
            await fonts('君の名は', 'und', 'song'), await fonts('Emma', 'en', 'song')]
    })
    assert.match(r[0].family, /^"?mg-song/, 'a Chinese book that says English')
    assert.doesNotMatch(r[1].family, /mg-|^Georgia$/, 'its own')
    assert.deepEqual(r.map(x => x.chinese), [true, true, false, false])
    assert.deepEqual(r.map(x => x.names), [true, true, false, false], 'the names Chinese books ask for')
    assert.deepEqual(r.slice(2).map(x => x.family), ['Georgia', 'Georgia'])
})

test('what is drawn black on white goes with the theme, pictures stay', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const drawn = (ink, ground, lines = 5) => {
            const c = Object.assign(document.createElement('canvas'), { width: 44, height: 51 })
            const g = c.getContext('2d')
            if (ground) Object.assign(g, { fillStyle: ground }).fillRect(0, 0, 44, 51)
            g.fillStyle = ink
            for (let n = 0; n < lines; n++) g.fillRect(6, 6 + n * 10, 32, 4)
            return `src="${c.toDataURL()}"`
        }
        const chapter = `<!DOCTYPE html><html><body>
            <p>字<img id="glyph" style="height:1em" ${drawn('#000', '#fff')}>字<img id="clear" style="height:1em" ${drawn('#000')}></p>
            <p>注<img id="icon" style="height:1em" ${drawn('#06c', '#fff')}></p>
            <p>图<img id="diagram" style="height:9em" ${drawn('#000', '#fff', 2)}></p>
            <p>图<img id="photo" style="height:9em" ${drawn('#000', '#999', 2)}></p>
            <p>图<img id="chart" style="height:9em" ${drawn('#c00', '#fff', 2)}></p></body></html>`
        const cover = `<!DOCTYPE html><html><body><div><img id="cover" ${drawn('#000', '#fff', 2)} style="width:80%"></div></body></html>`
        globalThis.__answer = m => m.type === 'section' ? (m.index ? cover : chapter) : null
        await reader.open({ sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'zh', options: { view: 'paged' } })
        const doc = await t.until(() => t.doc(0)?.querySelector('#diagram[data-mg-ink]') && t.doc(0), 'the drawing')
        await t.sleep(100)
        const look = el => {
            const { filter, mixBlendMode } = el.ownerDocument.defaultView.getComputedStyle(el)
            return `${filter} ${mixBlendMode}`
        }
        const looks = () => Object.fromEntries([...doc.images].map(i => [i.id, look(i)]))
        const spacing = getComputedStyle(doc.body).textAutospace
        const light = looks()
        reader.setOptions({ theme: { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true } })
        const dark = looks()
        await t.view().renderer.goTo({ index: 1, anchor: () => 0 })
        const second = await t.until(() => t.doc(1)?.getElementById('cover'), 'the cover')
        await t.sleep(200)
        const box = second.getBoundingClientRect(), page = second.ownerDocument.documentElement.getBoundingClientRect()
        return { light, dark, spacing, cover: look(second), off: Math.abs((box.top + box.bottom) / 2 - (page.top + page.bottom) / 2) }
    })
    const stays = { icon: 'none normal', photo: 'none normal', chart: 'none normal' }
    assert.deepEqual(r.light, { glyph: 'none multiply', clear: 'none multiply', diagram: 'none multiply', ...stays })
    assert.deepEqual(r.dark, { glyph: 'invert(1) screen', clear: 'invert(1) screen', diagram: 'invert(1) screen', ...stays })
    assert.equal(r.cover, 'none normal', 'a page that is one picture shows it as it is')
    assert.ok(r.off < 8, `and in the middle: ${r.off}px off`)
    assert.equal(r.spacing, 'normal', 'Chinese stands off from numbers')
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

test("Highlight draws at once, and its menu has the note's button", async (page, assert) => {
    const a = await highlightIn(page, 'London')
    const r = await page.evaluate(async () => {
        const buttons = t.buttons()
        const at = t.at()
        t.press('Note')
        return { buttons, note: t.since(at, 'note')[0].annotation.id }
    })
    assert.deepEqual(r.buttons.slice(-3), ['Note', 'Copy', 'Delete'])
    assert.equal(r.note, a.id)
})

test("a highlight's menu fits a phone, its note shown, with a dot on the page", async (page, assert) => {
    const a = await highlightIn(page, 'London')
    const r = await page.evaluate(async a => {
        const doc = t.doc(0)
        reader.hideMenu()
        reader.addAnnotation({ ...a, note: 'By road, not rail.' })
        // foliate draws it once it has resolved its position.
        const svg = t.contents().find(c => c.doc === doc).overlayer.element
        const dot = await t.until(() => svg.querySelector('circle'), 'the dot', 2000)
            .catch(() => null)
        const range = t.select(doc, 'London')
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

test("a word's sentence takes the quotes that close it, and ends at no ellipsis or initial", async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        const doc = await t.openChapter(`<p>He ran. “Where are you going?” she asked.</p>
            <p>她笑了。他说：“你好。”然后他走了。</p>
            <p>She said... maybe later. Wait...what? Yes.</p>
            <p>Then U.S. troops left. J. K. Rowling wrote it. He turned on the light, then turned around.</p>`)
        const ask = async (text, nth = 0) => {
            const at = t.at()
            t.select(doc, text, nth)
            const m = await t.until(() => t.since(at, 'lookup')[0], 'the card')
            reader.hideMenu()
            return [m.context, m.contextAt]
        }
        const out = {}
        for (const [word, nth] of [['asked'], ['你好'], ['走'], ['maybe'], ['what'], ['troops'], ['wrote'], ['turned', 1]]) {
            out[word] = await ask(word, nth)
        }
        reader.endLookup()
        const at = t.at()
        t.select(doc, 'turned around')
        out.phrase = await t.until(() => t.since(at, 'prefetch')[0], 'the prefetch')
        return out
    })
    assert.deepEqual(r.asked, ['“Where are you going?” she asked.', 27])
    assert.deepEqual(r['你好'], ['他说：“你好。”', 4])
    assert.deepEqual(r['走'], ['然后他走了。', 3])
    assert.deepEqual(r.maybe, ['She said... maybe later.', 12])
    assert.deepEqual(r.what, ['Wait...what?', 7])
    assert.deepEqual(r.troops, ['Then U.S. troops left.', 10])
    assert.deepEqual(r.wrote, ['J. K. Rowling wrote it.', 14])
    assert.deepEqual(r.turned, ['He turned on the light, then turned around.', 29])
    assert.equal(r.phrase.context, 'He turned on the light, then turned around.')
    assert.equal(r.phrase.contextAt, 29)
})

test('ruby readings are left out of the words, the copy, the highlight and the sentence', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        const doc = await t.openChapter(`<p>前に<ruby>漢字<rp>(</rp><rt>かんじ</rt><rp>)</rp></ruby>と<ruby>言<rt>い</rt></ruby>う語。</p>`)
        const [first, second] = doc.querySelectorAll('ruby')
        const pick = ruby => {
            const range = doc.createRange()
            range.setStartBefore(ruby)
            range.setEndAfter(ruby)
            const sel = doc.getSelection()
            sel.removeAllRanges()
            sel.addRange(range)
            return range.toString()
        }
        let at = t.at()
        const raw = pick(second)
        const lookup = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        reader.hideMenu()
        pick(first)
        await t.until(() => !t.menu().hidden, 'the menu')
        at = t.at()
        t.press('Copy')
        const copy = t.since(at, 'copy')[0].text
        await t.sleep(400)
        reader.setOptions({ instantLookup: false })
        pick(first)
        await t.until(() => !t.menu().hidden, 'the menu')
        at = t.at()
        t.press('Highlight')
        const saved = await t.until(() => t.since(at, 'annotation')[0]?.annotation, 'the highlight')
        return { raw, lookup, copy, saved: saved.text }
    })
    assert.equal(r.raw, '言い', 'the selection itself holds the reading')
    assert.equal(r.lookup.text, '言')
    assert.equal(r.lookup.context, '前に漢字と言う語。')
    assert.equal(r.lookup.contextAt, 5)
    assert.equal(r.copy, '漢字')
    assert.equal(r.saved, '漢字')
})

test('a reading looked up on its own goes without the sentence, which leaves it out', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        const doc = await t.openChapter('<p>前に<ruby>漢字<rt>かんじ</rt></ruby>と言う語。</p>')
        const at = t.at()
        const range = doc.createRange()
        range.selectNodeContents(doc.querySelector('rt').firstChild)
        const sel = doc.getSelection()
        sel.removeAllRanges()
        sel.addRange(range)
        const { text, context, contextAt } = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        return { text, context, contextAt }
    })
    assert.deepEqual(r, { text: 'かんじ', context: 'かんじ', contextAt: 0 })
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

test("of several highlights under a tap the smallest opens, and a search's mark or the voice's takes no tap", async (page, assert) => {
    const small = await highlightIn(page, 'London')
    await page.evaluate(() => reader.hideMenu())
    const big = await highlightIn(page, 'The coaches left London')
    const r = await page.evaluate(async (small, big) => {
        reader.addAnnotation({ ...small, note: 'small-note' })
        reader.addAnnotation({ ...big, note: 'big-note' })
        const doc = t.doc(0)
        const range = doc.createRange()
        const text = doc.getElementById('dawn').firstChild
        range.setStart(text, 17)
        range.setEnd(text, 23)
        const rect = range.getClientRects()[0]
        const tapOnLondon = async () => {
            reader.hideMenu()
            await t.tap(doc, rect.left + rect.width / 2, rect.top + rect.height / 2)
            await t.until(() => !t.menu().hidden, 'the highlight menu')
            return t.menu().querySelector('.preview').textContent
        }
        const first = await tapOnLondon()
        await reader.search('London')
        await t.until(() => t.since(0, 'searchDone')[0], 'the search')
        const searching = await tapOnLondon()
        reader.clearSearch()
        const speaking = reader.ttsMark(0, text.data, 0, '', 17, 23) && await tapOnLondon()
        return { first, searching, speaking }
    }, small, big)
    assert.deepEqual(r, { first: 'small-note', searching: 'small-note', speaking: 'small-note' })
})

test('a tap at the edge turns the page over a highlight, and the Notes list opens its menu', async (page, assert) => {
    const long = await highlightIn(page, 'The coaches left London at dawn')
    const r = await page.evaluate(async a => {
        reader.hideMenu()
        const doc = t.doc(0)
        const frame = doc.defaultView.frameElement.getBoundingClientRect()
        const line = t.select(doc, 'The coaches left London at dawn').getClientRects()[0]
        doc.getSelection().removeAllRanges()
        const tapAt = x => t.tap(doc, x - frame.left, line.top + line.height / 2)
        const menu = () => !t.menu().hidden
        const page = () => t.view().renderer.page
        const start = page()
        await tapAt(innerWidth / 2)
        const middle = { menu: menu(), turned: page() !== start }
        reader.hideMenu()
        await t.sleep(450)
        await tapAt(frame.left + line.left + 4)
        await t.sleep(450)
        // The first page: the left edge has nowhere to go, but takes the tap.
        const edge = { menu: menu(), sent: __messages.at(-1)?.type }
        // Where taps turn no pages, an edge opens it too.
        reader.setOptions({ taps: 'none' })
        await tapAt(frame.left + line.left + 4)
        const none = menu()
        reader.setOptions({ taps: 'margins' })
        reader.hideMenu()
        await reader.goToStored(a.cfi, a.index, a.id)
        return { middle, edge, none, list: menu() }
    }, long)
    assert.deepEqual(r, {
        middle: { menu: true, turned: false },
        edge: { menu: false, sent: 'edgeTap' },
        none: true,
        list: true,
    })
})

test('a tap on a fixed-layout page counts where it is on the screen', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/fixed.epub' })
        await t.until(() => t.since(at, 'opened')[0], 'the book')
        const { doc } = await t.until(() => t.contents().find(c => c.index === 0), 'the page')
        const frame = doc.defaultView.frameElement
        const box = frame.getBoundingClientRect()
        const scale = box.width / frame.offsetWidth
        const sent = async x => {
            const from = t.at()
            await t.tap(doc, (x - box.left) / scale, 10)
            await t.sleep(450)
            return t.since(from).map(m => m.type).filter(type => type === 'chrome' || type === 'edgeTap')
        }
        const middle = await sent(innerWidth * 0.5), right = await sent(innerWidth * 0.9)
        // A picture is the page here, however small.
        doc.body.insertAdjacentHTML('beforeend', `<img style="position: fixed; left: 0; top: 0; width: 100%; height: 40px"
            src="data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///ywAAAAAAQABAAACAUwAOw=="/>`)
        return { scale, middle, right, picture: await sent(innerWidth * 0.5) }
    })
    assert.ok(Math.abs(r.scale - 1) > 0.1, `the page is drawn at ${r.scale}`)
    assert.deepEqual([r.middle, r.right, r.picture], [['chrome'], ['edgeTap'], ['chrome']])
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

test('reduced motion turns slide and curl at once', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const renderer = t.view().renderer
        const look = () => ({ animated: renderer.hasAttribute('animated'), style: renderer.getAttribute('turn-style') })
        const out = {}
        for (const pageTurn of ['slide', 'curl']) {
            reader.setOptions({ pageTurn, reducedMotion: false })
            out[pageTurn] = look()
            reader.setOptions({ reducedMotion: true })
            out[`${pageTurn}Still`] = look()
        }
        const before = __messages.filter(m => m.type === 'relocate').at(-1)?.fraction
        await reader.next()
        out.moved = await t.until(() => __messages.filter(m => m.type === 'relocate').at(-1)?.fraction > before, 'the next page')
        reader.setOptions({ reducedMotion: false })
        out.back = look()
        return out
    })
    assert.deepEqual(r, {
        slide: { animated: true, style: 'slide' }, slideStill: { animated: false, style: null },
        curl: { animated: true, style: 'curl' }, curlStill: { animated: false, style: null },
        moved: true, back: { animated: true, style: 'curl' },
    })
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

test('indented paragraphs leave centred lines, and in English the first one, alone', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const indents = async language => {
            globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><h1>One</h1><p>First.</p>'
                + '<p>Second.</p><p style="text-align: center">* * *</p></body></html>' : null
            await reader.open({ sections: [{ title: 'One' }], title: 'Web', language, options: { paragraphs: 'indent' } })
            const { doc } = await t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild), 'the chapter')
            return [...doc.querySelectorAll('p')].map(p => {
                const style = doc.defaultView.getComputedStyle(p)
                return parseFloat(style.textIndent) / parseFloat(style.fontSize)
            })
        }
        return { en: await indents('en'), zh: await indents('zh') }
    })
    assert.deepEqual(r, { en: [0, 1.4, 0], zh: [2, 2, 0] })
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

// ---------------------------------------------------------------------------
// Read aloud: marks, textAt and readFrom
// ---------------------------------------------------------------------------

/** Gives the page `t.openChapter(body)`, which opens one web chapter and
 * records the read-aloud marks drawn: `t.live()` is { key: text } for the
 * marks now on the page and `t.where(key)` the id of the block a mark
 * starts in. */
const chapterHelpers = () => {
    t.openChapter = async (body, options = {}) => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body>${body}</body></html>` : null
        reader.setOptions(options)
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const content = await t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild),
            'the chapter')
        const marks = new Map()
        const { overlayer } = content
        const add = overlayer.add.bind(overlayer)
        const remove = overlayer.remove.bind(overlayer)
        overlayer.add = (key, range, ...rest) => {
            const parent = range.startContainer.parentElement
            marks.set(key, { text: range.toString(), at: parent.closest('[id]')?.id })
            return add(key, range, ...rest)
        }
        overlayer.remove = key => {
            marks.delete(key)
            return remove(key)
        }
        t.live = () => Object.fromEntries([...marks].map(([k, v]) => [k, v.text]))
        t.where = key => marks.get(key)?.at
        t.overlayer = overlayer
        return content.doc
    }
}

test('read aloud marks the right one of a repeated line', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p id="a">Go on.</p><p>Stop.</p><p id="b">Go on.</p><p id="c">Go on.</p>')
        const at = (start, before) => reader.ttsMark(0, 'Go on.', start, before) && t.where('mg-tts')
        return {
            // By its place in the section's text,
            placed: [at(0, ''), at(13, 'Go on. Stop. '), at(20, 'Go on. Stop. Go on. ')],
            // or by the text before it, where the app's text ran longer.
            shifted: [at(33, 'Stop. '), at(40, 'Stop. Go on. ')],
            live: t.live(),
        }
    })
    assert.deepEqual(r, { placed: ['a', 'b', 'c'], shifted: ['b', 'c'], live: { 'mg-tts': 'Go on.' } })
})

test('read aloud marks lines split by br, and text sitting in a div', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<p id="p">First line<br>Second line<br/>
            Third line</p><div id="d">Loose start<p>Inside</p>Loose end</div><p>Tail</p>`)
        const marked = text => reader.ttsMark(0, text, 0) && t.live()['mg-tts']
        return {
            lines: ['First line', 'Second line', 'Third line'].map(marked),
            loose: ['Loose start', 'Inside', 'Loose end'].map(marked),
            // A block boundary is a space in the text, not nothing.
            across: marked('Loose end Tail'),
            glued: reader.ttsMark(0, 'Loose endTail', 0),
        }
    })
    assert.deepEqual(r.lines, ['First line', 'Second line', 'Third line'])
    assert.deepEqual(r.loose, ['Loose start', 'Inside', 'Loose end'])
    assert.match(r.across, /^Loose end\s*Tail$/)
    assert.equal(r.glued, false)
})

test('read aloud marks a unit that crosses em, a and ruby', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<p id="p">An <em>emphatic</em> <a href="#x">linked</a>, <b>bold</b>
            and <ruby>漢<rp>(</rp><rt>かん</rt><rp>)</rp></ruby>字 end.</p>`)
        const text = 'An emphatic linked, bold and 漢字 end.'
        const ok = reader.ttsMark(0, text, 0)
        const live = t.live()['mg-tts']
        reader.ttsMark(0, text, 0, '', 3, 11)
        return { ok, live, word: t.live()['mg-tts-word'] }
    })
    assert.ok(r.ok)
    assert.equal(r.live.replace(/\s+/g, ' '), 'An emphatic linked, bold and 漢(かん)字 end.', 'the range still spans the readings')
    assert.equal(r.word, 'emphatic')
})

test('read aloud marks a word at the start, middle and end of a unit', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>Before.</p><p id="u">Alpha beta gamma delta.</p>')
        const text = 'Alpha beta gamma delta.'
        const word = (s, e) => {
            reader.ttsMark(0, text, 8, 'Before. ', s, e)
            return t.live()
        }
        return {
            start: word(0, 5), middle: word(6, 10), end: word(17, 23),
            // The whole unit stays marked while the word moves.
            none: word(-1, -1), past: word(17, 99),
            nodes: t.overlayer.element.querySelectorAll('g').length,
        }
    })
    assert.deepEqual(r.start, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'Alpha' })
    assert.deepEqual(r.middle, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'beta' })
    assert.deepEqual(r.end, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'delta.' })
    assert.deepEqual(r.none, { 'mg-tts': 'Alpha beta gamma delta.' })
    assert.deepEqual(r.past, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'delta.' })
    assert.equal(r.nodes, 2, 'one drawing for the unit, one for the word')
})

test('ttsMark says no, and clears, for a section not loaded or text not there', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>Only this.</p>')
        const out = { yes: reader.ttsMark(0, 'Only this.', 0, '', 0, 4), live: t.live() }
        out.absent = reader.ttsMark(0, 'Not here.', 0)
        out.afterAbsent = t.live()
        reader.ttsMark(0, 'Only this.', 0)
        out.unloaded = reader.ttsMark(5, 'Only this.', 0)
        out.afterUnloaded = t.live()
        reader.ttsMark(0, 'Only this.', 0, '', 0, 4)
        reader.ttsClear()
        out.cleared = t.live()
        out.empty = reader.ttsMark(0, '', 0)
        return out
    })
    assert.equal(r.yes, true)
    assert.deepEqual(r.live, { 'mg-tts': 'Only this.', 'mg-tts-word': 'Only' })
    assert.equal(r.absent, false)
    assert.deepEqual(r.afterAbsent, {})
    assert.equal(r.unloaded, false)
    assert.deepEqual(r.afterUnloaded, {})
    assert.deepEqual(r.cleared, {})
    assert.equal(r.empty, false)
})

test('moving the word reuses the section index and the unit mark', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>One two three four five.</p><p>Six seven eight.</p>')
        const before = reader.ttsStats().indexes
        const text = 'One two three four five.'
        let marks = 0
        const add = t.overlayer.add
        t.overlayer.add = (key, ...rest) => {
            if (key === 'mg-tts') marks++
            return add(key, ...rest)
        }
        for (const [s, e] of [[-1, -1], [0, 3], [4, 7], [8, 13], [14, 18], [19, 23]]) reader.ttsMark(0, text, 0, '', s, e)
        const sameUnit = { indexes: reader.ttsStats().indexes - before, marks }
        reader.ttsMark(0, 'Six seven eight.', 24, text, 0, 3)
        const nextUnit = { indexes: reader.ttsStats().indexes - before, marks }
        reader.ttsClear()
        reader.ttsMark(0, text, 0)
        return { sameUnit, nextUnit, afterClear: reader.ttsStats().indexes - before }
    })
    assert.deepEqual(r.sameUnit, { indexes: 1, marks: 1 })
    assert.deepEqual(r.nextUnit, { indexes: 1, marks: 2 })
    assert.equal(r.afterClear, 1, 'a unit in the same document, not another index')
})

test('read aloud leaves out what the app does not speak', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<aside id="x">Sidebar words.</aside>
            <p id="n">Nobody spoke of the war<a epub:type="noteref" href="#f">1</a>, nor of peace<sup><a href="#g">2</a></sup>.</p>
            <figure><img alt="" src="data:,"><figcaption>A caption.</figcaption></figure>
            <p id="r"><ruby>漢<rp>(</rp><rt>かん</rt><rp>)</rp></ruby>字 end.</p>
            <p id="s">Last<span role="doc-pagebreak">47</span> line.</p>`)
        const found = text => reader.ttsMark(0, text, 0)
        const out = {
            note: found('Nobody spoke of the war, nor of peace.'),
            ruby: found('漢字 end.'),
            page: found('Last line.'),
            sidebar: found('Sidebar words.'),
            caption: found('A caption.'),
            withNote: found('Nobody spoke of the war1, nor of peace2.'),
        }
        // The first spoken text on the screen is not the sidebar's.
        out.top = reader.textAt().after.slice(0, 41)
        return out
    })
    assert.deepEqual(r, {
        note: true, ruby: true, page: true, sidebar: false, caption: false, withNote: false,
        top: 'Nobody spoke of the war, nor of peace. 漢字',
    })
})

test('textAt gives the text from the first visible character', async (page, assert) => {
    const r = await page.evaluate(async () => {
        await t.sleep(100)
        const top = reader.textAt()
        await t.goToSection(0, 0.5)
        await t.sleep(300)
        const mid = reader.textAt()
        // What textAt says starts the screen can be found and is on it.
        const found = reader.ttsMark(mid.index, mid.after.slice(0, 40), 0, mid.before)
        const marked = t.contents()[0].overlayer.element.querySelectorAll('g').length
        return { top, mid, found, marked }
    })
    assert.equal(r.top.index, 0)
    assert.equal(r.top.before, '')
    assert.match(r.top.after, /^Chapter One The coaches left London at dawn, and by noon/)
    assert.equal(r.top.after.length, 200)
    assert.equal(r.mid.index, 0)
    assert.equal(r.mid.before.length, 100)
    assert.equal(r.mid.after.length, 200)
    assert.equal(r.found, true)
    assert.equal(r.marked, 1)
})

test('Read aloud in the menu sends where the selection starts', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const plain = () => {
            t.select(t.doc(0), 'travellers had reached')
            return t.until(() => !t.menu().hidden, 'the menu').then(() => t.buttons())
        }
        const without = await plain()
        t.doc(0).getSelection().removeAllRanges()
        await t.until(() => t.menu().hidden, 'the menu to go')
        reader.setOptions({ labels: { readAloud: 'Read aloud' } })
        const buttons = await plain()
        const at = t.at()
        t.press('Read aloud')
        const sent = t.since(at, 'readFrom')
        return {
            without, buttons, sent, hidden: t.menu().hidden,
            collapsed: t.doc(0).getSelection().isCollapsed,
        }
    })
    assert.ok(!r.without.includes('Read aloud'))
    assert.deepEqual(r.buttons.at(-1), 'Read aloud')
    assert.equal(r.sent.length, 1)
    const [sent] = r.sent
    assert.equal(sent.index, 0)
    assert.match(sent.before, /by noon the $/)
    assert.match(sent.after, /^travellers had reached Bath\. Nobody on the road spoke of the war, though/)
    assert.ok(sent.before.length <= 100 && sent.after.length === 200)
    assert.ok(r.hidden && r.collapsed, 'the menu and selection close')
})

/** Gives the page `t.voice`: the book's text as the app would take it, the
 * voice said at a paragraph of it, and where that is. */
const voiceHelpers = () => {
    const spoken = doc => [...doc.querySelectorAll('h1, p')]
        .filter(p => !p.closest('aside')).map(p => {
            const copy = p.cloneNode(true)
            for (const ref of copy.querySelectorAll('a[*|type~="noteref"], a[epub\\:type]')) ref.remove()
            return copy.textContent.replace(/\s+/g, ' ').trim()
        })
    t.voice = {
        /** Says [word] (its nth, or none) of paragraph [i] of section [index]. */
        say: async (index, i, word) => {
            const doc = await t.view().book.sections[index].createDocument()
            const units = spoken(doc)
            const before = units.slice(0, i).map(u => `${u} `).join('')
            const text = units[i]
            const at = word ? text.indexOf(word) : -1
            return reader.ttsMark(index, text, before.length, before.slice(-100), at, word ? at + word.length : -1)
        },
        /** Whether the word last said is on the screen. */
        shown: () => {
            for (const { overlayer } of t.contents()) {
                const mark = overlayer?.element.querySelectorAll('g') ?? []
                for (const g of mark) {
                    if (Number(g.style.opacity) !== 0.55) continue
                    const r = g.getBoundingClientRect()
                    const x = r.left + r.width / 2, y = r.top + r.height / 2
                    return x >= 0 && x < innerWidth && y >= 44 && y < innerHeight - 40
                }
            }
            return false
        },
    }
}

test('the page goes with the voice, turning only when its word is off the screen', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const view of ['paged', 'scrolled']) {
        const r = await page.evaluate(async view => {
            reader.setOptions({ view })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            reader.ttsClear()
            await t.goToSection(0, 0)
            await t.sleep(1000)
            let scrolls = 0
            const renderer = t.view().renderer
            const scroll = renderer.scrollToAnchor.bind(renderer)
            renderer.scrollToAnchor = (...a) => { scrolls++; return scroll(...a) }
            const last = t.doc(0).querySelectorAll('h1, body > p').length - 1
            const at = t.at()
            await t.voice.say(0, 1, 'London')
            const first = { scrolls, shown: t.voice.shown() }
            await t.voice.say(0, last, 'zephyr')
            await t.until(t.voice.shown, 'the word on screen')
            await t.sleep(200)
            const then = scrolls
            for (let i = 0; i < 5; i++) {
                await t.voice.say(0, last, 'zephyr')
                await t.sleep(20)
            }
            return { first, then, after: scrolls, shown: t.voice.shown(), away: t.since(at, 'ttsAway') }
        }, view)
        assert.deepEqual(r, {
            first: { scrolls: 0, shown: true }, then: 1, after: 1, shown: true, away: [],
        }, view)
    }
})

test('the last words of a scrolled chapter are brought onto the screen', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', continuous: false })
        await t.until(() => t.view().renderer.scrolled && t.doc(0), 'the layout')
        await t.goToSection(1, 0)
        await t.until(() => t.doc(1), 'chapter two')
        await t.sleep(1000)
        const units = t.doc(1).querySelectorAll('h1, body > p')
        const end = units[units.length - 1].textContent.split(/\s+/).at(-1)
        const at = t.at()
        await t.voice.say(1, units.length - 1, end)
        await t.sleep(800)
        return { shown: t.voice.shown(), away: t.since(at, 'ttsAway') }
    })
    assert.deepEqual(r, { shown: true, away: [] })
})

test('a fixed-layout book, its pages drawn smaller, goes with the voice', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/fixed.epub' })
        await t.until(() => t.since(at, 'opened')[0], 'the book')
        const page = await t.until(() => t.contents().find(c => c.index === 0), 'the page')
        await t.sleep(900)
        const from = t.at()
        const away = () => t.since(from, 'ttsAway').map(m => m.away)
        const index = () => t.view().renderer.index
        await t.voice.say(0, 1, 'Bath')
        // In the page's own size the word is off the screen's right edge.
        const beyond = t.select(page.doc, 'Bath').getBoundingClientRect().left > innerWidth
        page.doc.getSelection().removeAllRanges()
        await reader.next()
        await t.until(() => away().length === 1, 'the page to say it left')
        await reader.prev()
        await t.until(() => away().length === 2, 'the page to say it is back')
        await t.sleep(900)
        // On to the next page, then to the other one of the same spread.
        const pages = []
        for (const i of [1, 2]) {
            await t.voice.say(i, 0, 'Chapter')
            await t.until(() => index() === i, `page ${i}`, 2000).catch(() => null)
            await t.sleep(100)
            pages.push(index())
        }
        return { beyond, pages, away: away() }
    })
    assert.deepEqual(r, { beyond: true, pages: [1, 2], away: [true, false] })
})

test('reading from the top of a page leaves the page where it is', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const view of ['paged', 'scrolled']) {
        const r = await page.evaluate(async view => {
            reader.setOptions({ view, insets: { top: 60, bottom: 60 } })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            await t.goToSection(0, 0)
            const out = []
            for (let i = 0; i < 4; i++) {
                await reader.next()
                await t.sleep(1200)
                const { index, before, after } = reader.textAt()
                const at = t.at()
                reader.ttsMark(index, after.slice(0, 60), 0, before, 0, after.search(/\s|$/))
                const shown = t.voice.shown()
                await t.sleep(400)
                out.push([shown, t.voice.shown(), t.since(at, 'relocate').length, t.since(at, 'ttsAway').length])
                reader.ttsClear()
            }
            return out
        }, view)
        assert.deepEqual(r, Array(4).fill([true, true, 0, 0]), view)
    }
})

test('a page turned away from the voice stays, until the voice or the reader comes back', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const view of ['paged', 'scrolled']) {
        const r = await page.evaluate(async view => {
            reader.setOptions({ view })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            await t.goToSection(0, 0)
            await t.voice.say(0, 1, 'London')
            const turn = async () => {
                for (let i = 0; i < 2; i++) { await reader.next(); await t.sleep(400) }
            }
            const at = t.at()
            const away = () => t.since(at, 'ttsAway').map(m => m.away)
            await turn()
            await t.until(() => away().length, 'the page to say it left')
            await t.sleep(900)
            await t.voice.say(0, 1, 'noon')
            await t.voice.say(0, 2, 'Nobody')
            await t.sleep(300)
            const out = { left: away(), stayed: !t.voice.shown() }
            reader.ttsFollow()
            await t.until(t.voice.shown, 'the page to come back')
            out.back = away()
            // Away again, and the voice arrives where the reader is.
            await turn()
            await t.until(() => away().length === 3, 'the page to say it left again')
            const here = reader.textAt().after.slice(0, 30)
            reader.ttsMark(0, here, 0, reader.textAt().before, 0, 8)
            out.met = away()
            return out
        }, view)
        assert.deepEqual(r, { left: [true], stayed: true, back: [true, false], met: [true, false, true, false] }, view)
    }
})

test('the page opens the chapter the voice goes on to, unless it was turned away', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        await t.voice.say(0, 1, 'London')
        await t.sleep(900)
        const section = () => t.since(0, 'relocate').at(-1).index
        const found = await t.voice.say(2, 1, 'road')
        await t.until(() => section() === 2 && t.voice.shown(), 'chapter three')
        const out = { found, at: section() }
        await t.goToSection(0, 0)
        await t.until(() => t.since(0, 'ttsAway').at(-1)?.away, 'the page to say it left')
        await t.sleep(900)
        await t.voice.say(1, 0, 'Two')
        await t.sleep(300)
        out.stayed = section()
        reader.ttsFollow()
        // The place reported, and so saved, is the voice's chapter.
        await t.until(() => section() === 1 && t.voice.shown(), 'chapter two')
        return out
    })
    assert.deepEqual(r, { found: false, at: 2, stayed: 0 })
})

test('the voice does not turn the page under a menu, a card or a finger', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        const last = t.doc(0).querySelectorAll('h1, body > p').length - 1
        const doc = t.doc(0)
        await t.voice.say(0, 1, 'London')
        t.select(doc, 'travellers had reached')
        await t.until(() => !t.menu().hidden, 'the menu')
        await t.sleep(900)
        await t.voice.say(0, last, 'zephyr')
        await t.sleep(300)
        const out = { menu: [t.voice.shown(), t.menu().hidden] }
        reader.hideMenu()
        doc.getSelection().removeAllRanges()
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true }))
        await t.voice.say(0, last, 'zephyr')
        await t.sleep(300)
        out.finger = t.voice.shown()
        await t.sleep(900)
        await t.voice.say(0, last, 'zephyr')
        await t.until(t.voice.shown, 'the page to go with the voice again')
        return out
    })
    assert.deepEqual(r, { menu: [false, false], finger: false })
})

test('the voice is found in a chapter so long that the page holds it in parts', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        reader.setOptions({})
        const at = t.at()
        await reader.open({ url: '/book/long.epub' })
        await t.until(() => t.since(at, 'relocate').length, 'the book')
        await t.sleep(900)
        const whole = await t.view().book.sections[0].createDocument()
        const units = [...whole.querySelectorAll('p')].map(p => p.textContent)
        // "Yes." is every fifth line: the 1,500th is in a part not loaded.
        const line = units.length - 500
        const yes = units.findIndex((u, i) => i >= line && u === 'Yes.')
        const found = await t.voice.say(0, yes + 1, 'Yes.')
        await t.until(t.voice.shown, 'the line on the screen')
        const doc = t.contents().find(c => c.overlayer.element.querySelector('g')).doc
        const ps = [...doc.querySelectorAll('p')]
        const mark = doc.defaultView.frameElement
        const onScreen = ps.filter(p => {
            const r = p.getClientRects()[0], f = mark.getBoundingClientRect()
            return r && f.left + r.left >= 0 && f.left + r.left < innerWidth
        }).map(p => ps.indexOf(p))
        // A line the page can't find leaves it where it is.
        const was = reader.textAt().after
        for (const word of [0, 4, 8]) {
            reader.ttsMark(0, 'Not in this chapter.', 9000, '', word, word + 3)
            await t.sleep(400)
        }
        return { found, yes, includes: onScreen.includes(yes), stayed: reader.textAt().after === was,
            moves: t.since(at, 'relocate').slice(-4).map(m => [m.reason, m.sectionFraction]) }
    })
    assert.equal(r.found, false, 'not on the page at first')
    assert.ok(r.includes, `line ${r.yes} is on the screen`)
    assert.ok(r.stayed, JSON.stringify(r.moves))
})

test('a book opens where the voice was, by its words', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const [url, paragraph] of [['/book/test.epub', 12], ['/book/long.epub', 1704]]) {
        const r = await page.evaluate(async (url, paragraph) => {
            await reader.open({ url })
            const whole = await t.view().book.sections[0].createDocument()
            const units = [...whole.querySelectorAll('h1, body > p')].map(p => p.textContent.replace(/\s+/g, ' ').trim())
            const before = units.slice(0, paragraph).map(u => `${u} `).join('')
            // The fraction points elsewhere: the text decides.
            const place = { section: t.view().book.sections[0].id, fraction: 0.3,
                start: before.length, before: before.slice(-100),
                after: units.join(' ').slice(before.length, before.length + 40) }
            const open = async position => {
                const at = t.at()
                await reader.open({ url, position })
                await t.until(() => t.since(at, 'relocate').length, 'the book')
                await t.sleep(300)
                const from = t.since(at, 'relocate').length
                const found = await t.voice.say(0, paragraph, units[paragraph].split(' ')[0])
                await t.sleep(300)
                return { found, shown: t.voice.shown(), moved: t.since(at, 'relocate').length > from,
                    starts: t.since(at, 'opened')[0].starts }
            }
            const { starts, ...there } = await open(place)
            // Words that are gone leave the fraction.
            await reader.open({ url, position: { ...place, after: 'No such words in it' } })
            await t.sleep(300)
            return { there, starts: [starts.length, starts.at(-1)], lost: t.since(0, 'relocate').at(-1).sectionFraction }
        }, url, paragraph)
        assert.deepEqual(r.there, { found: true, shown: true, moved: false }, url)
        assert.equal(r.starts[1].toFixed(6), '1.000000')
        assert.ok(r.lost > 0.2 && r.lost < 0.4, `${url}: ${r.lost}`)
    }
})

test('a page opened elsewhere stays there until asked to go to the voice', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        await t.goToSection(1, 0)
        await t.sleep(900)
        const at = t.at()
        const section = () => t.since(0, 'relocate').at(-1).index
        reader.ttsLeave()
        await t.voice.say(0, 1, 'London')
        await t.sleep(400)
        const stayed = section()
        reader.ttsFollow()
        await t.until(() => section() === 0 && t.voice.shown(), 'the voice')
        return { stayed, away: t.since(at, 'ttsAway').map(m => m.away) }
    })
    assert.deepEqual(r, { stayed: 1, away: [true, false] })
})

test('read aloud marks in light and dark themes', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const text = 'The coaches left London at dawn, and by noon the travellers had reached Bath.'
    const at = text.indexOf('London')
    const r = await page.evaluate(async (text, at) => {
        await t.openChapter(`<h1>Chapter One</h1><p>Before it, a short line.</p><p>${text}</p>
            <p>Nobody on the road spoke of the war, though everyone thought of it, and the
            lanterns by the quay were lit early that evening.</p>`)
        reader.ttsMark(0, text, 0, '', at, at + 6)
        await t.sleep(200)
        return t.live()
    }, text, at)
    assert.deepEqual(r, { 'mg-tts': text, 'mg-tts-word': 'London' })
    await page.shot('read-aloud-light')
    const dark = await page.evaluate(async () => {
        reader.setOptions({ theme: { bg: '#000000', fg: '#e5e5e7', link: '#6ea8ff', dark: true } })
        await t.sleep(300)
        return t.live()
    })
    assert.deepEqual(dark, r, 'the marks stay when the theme changes')
    await page.shot('read-aloud-dark')
})
