import { test } from './registry.mjs'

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

test('turning on into the next chapter counts as reading, scrolled or stopping at its end', async (page, assert) => {
    const stopping = { view: 'scrolled', continuous: false }
    const cases = {
        paged: { view: 'paged' },
        scrolled: { view: 'scrolled' },
        stopping,
        // A swipe past the chapter's end, pulled across or not animated.
        pulled: { ...stopping, pageTurn: 'slide' },
        swiped: { ...stopping, pageTurn: 'none' },
    }
    for (const [name, options] of Object.entries(cases)) {
        const reason = await page.evaluate(async (name, options) => {
            reader.setOptions(options)
            await t.until(() => t.view().renderer.scrolled === (options.view === 'scrolled'), 'the layout')
            await t.goToSection('0', 1)
            await t.until(() => t.doc(0), 'chapter one')
            await t.sleep(600)
            const at = t.at()
            const next = () => t.since(at, 'relocate').find(m => m.index === 1)
            if (name === 'pulled' || name === 'swiped') {
                const doc = t.doc(0)
                const send = (type, y) => {
                    const touch = new Touch({ identifier: 1, target: doc.body, clientX: 200, clientY: y, screenX: 200, screenY: y })
                    doc.dispatchEvent(new TouchEvent(type, {
                        bubbles: true, cancelable: true,
                        touches: type === 'touchend' ? [] : [touch], changedTouches: [touch],
                    }))
                }
                send('touchstart', 700)
                for (const y of [660, 600, 520, 420, 300]) {
                    send('touchmove', y)
                    await t.sleep(60)
                }
                send('touchend', 300)
            } else for (let i = 0; i < 3 && !next(); i++) {
                await reader.next()
                await t.sleep(400)
            }
            return (await t.until(next, 'chapter two')).reason
        }, name, options)
        // What BookReaderState._reading holds.
        assert.ok(['page', 'scroll', 'snap'].includes(reason), `${name}: ${reason}`)
    }
})

test("the app's curl pictures the pages beside this one without turning to them", async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'curl', nativeCurl: true })
        const renderer = t.view().renderer
        const doc = t.doc(0)
        const start = renderer.page
        const seen = []
        globalThis.__answer = m => m.type === 'grab' ? (seen.push(renderer.page - start), true) : null
        await t.until(async () => await reader.peek(1) === 'ok', 'the next page')
        seen.length = 0
        const at = t.at()
        const looks = [await reader.peek(1), await reader.peek(-1), await reader.peek(0)]
        const relocates = t.since(at, 'relocate').length
        // Not under a menu, whose going the app is told of.
        t.select(doc, 'The coaches left London at dawn')
        await t.until(() => !t.menu().hidden, 'the menu')
        looks.push(await reader.peek(1))
        const menu = t.at()
        reader.hideMenu()
        doc.getSelection().removeAllRanges()
        await t.sleep(400)
        // A finger finds its own page under it at once.
        let under
        const touch = new Touch({ identifier: 1, target: doc.body, clientX: 100, clientY: 400 })
        globalThis.__answer = m => m.type !== 'grab' ? null : new Promise(() => {
            doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true, touches: [touch], changedTouches: [touch] }))
            under = renderer.page - start
        })
        looks.push(await reader.peek(1))
        doc.dispatchEvent(new TouchEvent('touchend', { bubbles: true, touches: [], changedTouches: [touch] }))
        return {
            looks, seen, relocates, under, after: renderer.page - start,
            told: t.since(menu, 'changed').some(m => m.what === 'shown'),
        }
    })
    assert.deepEqual(r, {
        looks: ['ok', 'none', 'ok', 'busy', 'busy'],
        seen: [1, 0], relocates: 0, under: 0, after: 0, told: true,
    })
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

test('Fade fades in the page a tap or a swipe turns to, and not one that stays', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'fade', reducedMotion: false })
        const renderer = t.view().renderer
        let fades = 0
        document.getElementById('book').addEventListener('animationstart', () => fades++)
        const after = async turn => {
            const before = fades, page = renderer.page
            await turn()
            await t.sleep(400)
            return [renderer.page - page, fades - before]
        }
        const swipe = by => async () => {
            const doc = t.doc(0)
            const send = (type, x) => {
                const touch = new Touch({ identifier: 1, target: doc.body, clientX: x, clientY: 400, screenX: x, screenY: 400 })
                doc.dispatchEvent(new TouchEvent(type, {
                    bubbles: true, cancelable: true,
                    touches: type === 'touchend' ? [] : [touch], changedTouches: [touch],
                }))
            }
            send('touchstart', 300)
            for (let i = 1; i <= 5; i++) {
                send('touchmove', 300 - by * i / 5)
                await t.sleep(60)
            }
            await t.sleep(200)
            send('touchend', 300 - by)
        }
        return {
            // Back from the first page of all.
            stayed: await after(swipe(-250)),
            next: await after(() => reader.next()),
            swiped: await after(swipe(250)),
        }
    })
    assert.deepEqual(r, { stayed: [0, 0], next: [1, 1], swiped: [1, 1] })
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

test('a typed page is the one named, wherever it begins on the screen', async (page, assert) => {
    for (const view of ['paginated', 'scrolled']) {
        const r = await page.evaluate(async view => {
            await reader.open({ url: '/book/long.epub' })
            reader.setOptions({ view })
            await t.until(() => t.view().lastLocation, 'a place')
            const { total } = t.view().lastLocation.location
            const named = async move => {
                const at = t.at()
                await move()
                await t.until(() => t.since(at, 'relocate').length, 'the place')
                await t.sleep(300)
                return t.since(at, 'relocate').at(-1).location.current + 1
            }
            const typed = [2, 13, Math.round(total * 0.6), total - 1, total]
            const seen = []
            for (const n of typed) seen.push(await named(() => reader.goToPage(String(n))))
            // Turned back to, the screen is named by its first page again.
            await named(() => reader.goToPage('13'))
            await named(() => reader.next())
            const back = await named(() => reader.prev())
            return { typed, seen, back }
        }, view)
        assert.deepEqual(r.seen, r.typed, view)
        assert.ok(r.back <= 13, `${view}: ${JSON.stringify(r)}`)
    }
})
