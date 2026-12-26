import { test } from './registry.mjs'

test('scrolled, the text moves up by itself, waits for a finger and goes on from a hand', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled' })
        await t.sleep(300)
        const renderer = t.view().renderer
        const at = () => renderer.containerPosition
        const moved = async ms => {
            const from = at()
            await t.sleep(ms)
            return at() - from
        }
        const start = t.at()
        reader.autoScroll({ on: true, wpm: 3000 })
        const alone = await moved(1500)
        const told = t.since(start, 'relocate').map(m => m.auto === true)
        const doc = t.doc(0)
        const touch = new Touch({ identifier: 1, target: doc.body })
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true, touches: [touch] }))
        const touched = await moved(400)
        doc.dispatchEvent(new TouchEvent('touchend', { bubbles: true, touches: [] }))
        const lifted = await moved(400)
        reader.autoScroll({ on: true, wpm: 3000, hold: true })
        const held = await moved(400)
        reader.autoScroll({ on: true, wpm: 3000 })
        const jumped = at() + 300
        const byHand = t.at()
        renderer.containerPosition = jumped
        await t.sleep(1000)
        const after = at() - jumped
        const handTold = t.since(byHand, 'relocate')[0]?.auto === true
        reader.autoScroll({ on: false })
        const stopped = await moved(400)
        return { alone, told, touched, lifted, held, after, handTold, stopped, offset: renderer.subpixelOffset }
    })
    assert.ok(r.alone > 60, `moves by itself: ${r.alone}`)
    assert.ok(r.told.length > 0 && r.told.every(Boolean), `told as its own: ${r.told}`)
    assert.equal(r.touched, 0, 'still under a finger')
    assert.ok(r.lifted > 20, `goes on: ${r.lifted}`)
    assert.equal(r.held, 0, 'still while the app holds it')
    assert.ok(r.after > 0 && r.after < 200, `goes on from where a hand left it: ${r.after}`)
    assert.equal(r.handTold, false, 'a hand moved it')
    assert.equal(r.stopped, 0)
    assert.equal(r.offset, 0)
})

for (const continuous of [true, false]) {
    test(`scrolled, it goes on into the next chapter and stops at the end of the book, continuous ${continuous}`, async (page, assert) => {
        const r = await page.evaluate(async continuous => {
            reader.setOptions({ view: 'scrolled', continuous })
            await t.goToSection('c2', 0.9)
            await t.sleep(600)
            // One engine's lines end the book on this very screen.
            if (t.view().renderer.atEnd) t.view().renderer.containerPosition -= 300
            await t.sleep(600)
            const start = t.at()
            reader.autoScroll({ on: true, wpm: 20000 })
            const last = await t.until(() => t.since(start, 'autoScroll')[0], 'the end', 30000)
            // The place is told a moment after the last move, longer on a busy machine.
            await t.until(() => t.since(start, 'relocate').at(-1)?.atEnd, 'the last place')
            const relocates = t.since(start, 'relocate')
            return { on: last.on, sections: [...new Set(relocates.map(m => m.index))], end: relocates.at(-1)?.atEnd }
        }, continuous)
        const told = `continuous ${continuous}: ${JSON.stringify(r)}`
        assert.equal(r.on, false, told)
        assert.equal(r.sections.at(-1), 2, told)
        assert.ok(r.end, told)
    })
}

test('paged, the page turns once its words have had their time', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'paginated', pageTurn: 'none' })
        const start = t.at()
        const began = performance.now()
        reader.autoScroll({ on: true, wpm: 6000 })
        const turned = await t.until(() => t.since(start, 'relocate').find(m => m.reason === 'page'), 'a turn', 8000)
        const took = performance.now() - began
        // Held, it turns no page.
        reader.autoScroll({ on: true, wpm: 6000, hold: true })
        const at = t.at()
        await t.sleep(2600)
        const held = t.since(at, 'relocate').length
        reader.autoScroll({ on: false })
        // At the book's last page it stops.
        await reader.goToFraction(1)
        await t.sleep(500)
        const from = t.at()
        reader.autoScroll({ on: true, wpm: 6000 })
        const last = await t.until(() => t.since(from, 'autoScroll')[0], 'the end', 8000)
        return { took, auto: turned.auto, held, on: last.on }
    })
    assert.ok(r.took > 1500, `the words get their time: ${r.took}`)
    assert.equal(r.auto, true)
    assert.equal(r.held, 0)
    assert.equal(r.on, false)
})
