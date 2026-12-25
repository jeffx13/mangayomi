import { test } from './registry.mjs'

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
    assert.deepEqual(r, ['prefetch:left London at', 'menu:'])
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
        return [...new Set(t.since(at).map(m => m.type))]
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
        const sent = () => t.since(at)
        const slidOff = sent().length
        const passedOn = finger('touchstart', top + 8)
        doc.getSelection().removeAllRanges()
        await t.sleep(300)
        finger('touchend', top + 8)
        return { slidOff, passedOn, sent: sent().map(m => `${m.type}:${m.text}`) }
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

test('a passage gets Translate, and punctuation neither that, Ask AI nor Look up', async (page, assert) => {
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
        return { passage, phrase, comma, sent: t.since(at).map(m => m.type) }
    })
    assert.deepEqual(r.passage, ['Copy', 'Translate', 'Ask AI', 'Highlight'])
    assert.deepEqual(r.phrase, ['Copy', 'Look up', 'Ask AI', 'Highlight'])
    assert.deepEqual(r.comma, ['Copy', 'Highlight'])
    assert.deepEqual(r.sent, ['menu'], 'nothing looked up ahead')
})

test('Ask AI opens the card on it, a look-up does not', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false, labels: { readAloud: 'Read aloud' } })
        const doc = t.doc(0)
        t.select(doc, 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const buttons = t.buttons()
        const at = t.at()
        t.press('Ask AI')
        const asked = await t.until(() => t.since(at, 'lookup')[0], 'the card')
        // Open for these words: the menu offers neither way to it again.
        t.select(doc, 'coaches')
        await t.sleep(600)
        const open = t.buttons()
        // Copy closes the card, or the next words would go to it at once.
        t.press('Copy')
        t.select(doc, 'left London at')
        await t.until(() => t.buttons().includes('Look up'), 'the next menu')
        const next = t.at()
        t.press('Look up')
        const looked = await t.until(() => t.since(next, 'lookup')[0], 'the look-up')
        return { buttons, open, asked: [asked.text, asked.ask], looked: !!looked.ask }
    })
    assert.deepEqual(r.buttons, ['Copy', 'Look up', 'Ask AI', 'Highlight', 'Read aloud'])
    assert.deepEqual(r.open, ['Copy', 'Highlight', 'Read aloud'])
    assert.deepEqual(r.asked, ['coaches', true])
    assert.equal(r.looked, false)
})

test('a menu too wide for the screen takes two rows of whole buttons', async (page, assert) => {
    await page.resize(320)
    const r = await page.evaluate(async () => {
        await t.sleep(400)
        reader.setOptions({
            instantLookup: false,
            labels: {
                copy: 'Copier', lookup: 'Chercher', ask: "Demander à l'IA",
                highlight: 'Surligner', readAloud: 'Lire à voix haute',
            },
        })
        t.select(t.doc(0), 'coaches')
        await t.until(() => !t.menu().hidden, 'the menu')
        const menu = t.menu().getBoundingClientRect()
        const buttons = [...t.menu().querySelectorAll('button')].map(b => {
            const r = b.getBoundingClientRect()
            return {
                top: Math.round(r.top), height: r.height,
                whole: b.scrollWidth <= b.clientWidth && r.left >= menu.left && r.right <= menu.right + 0.5,
            }
        })
        return { left: menu.left, right: menu.right, width: innerWidth, buttons }
    })
    await page.shot('selection-menu-two-rows')
    assert.equal(r.width, 320)
    assert.ok(r.left >= 0 && r.right <= 320, `from ${r.left} to ${r.right}`)
    const tops = r.buttons.map(b => b.top)
    assert.deepEqual([...new Set(tops)].map(y => tops.filter(x => x === y).length), [3, 2])
    assert.ok(r.buttons.every(b => b.height >= 40 && b.whole), JSON.stringify(r.buttons))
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
            sent: t.since(at).map(m => m.type),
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
        const card = document.querySelector('#note .card')
        return {
            lookup, buttons: t.buttons(), text: getComputedStyle(card).color,
            actions: [...card.querySelectorAll('.actions button')].map(b => getComputedStyle(b).color),
        }
    })
    // Go to note and Close are in the card's own text color.
    assert.deepEqual(r.actions, [r.text, r.text])
    assert.equal(r.lookup.text, 'ended')
    assert.match(r.lookup.context, /^The war had ended a year before/)
    assert.equal(r.lookup.cfi, null)
    assert.deepEqual(r.buttons, ['Copy'])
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

test('the menu stays by its words while the page settles by itself, and goes with them', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        const words = t.select(t.doc(0), 'travellers had reached')
        await t.until(() => !t.menu().hidden, 'the menu')
        // A picture above them that loads late.
        const picture = t.doc(0).createElement('div')
        words.startContainer.parentElement.before(picture)
        const at = () => ({
            open: !t.menu().hidden, menu: parseFloat(t.menu().style.top), words: words.getClientRects()[0].top,
        })
        const settle = async height => {
            picture.style.height = height
            const from = t.at()
            t.view().renderer.render()
            await t.until(() => t.since(from, 'relocate').length, 'the place')
            return at()
        }
        const before = at()
        const moved = await settle('40px')
        return {
            stayed: moved.open, words: Math.round(moved.words - before.words),
            apart: Math.round(moved.menu - before.menu) - Math.round(moved.words - before.words),
            gone: !(await settle('150vh')).open,
        }
    })
    assert.ok(r.words > 20, `the words moved by ${r.words}`)
    assert.ok(Math.abs(r.apart) <= 1, `the menu is ${r.apart} away from where it was`)
    assert.deepEqual([r.stayed, r.gone], [true, true])
})

test('a held lookup stays open when the keyboard takes the selection', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        t.select(t.doc(0), 'coaches')
        await t.until(() => t.since(at, 'lookup')[0], 'the card')
        reader.holdLookup()
        await t.sleep(400)
        return {
            selected: String(t.doc(0).getSelection()),
            closed: t.since(at, 'lookupClose').length,
        }
    })
    assert.deepEqual(r, { selected: '', closed: 0 })
})
