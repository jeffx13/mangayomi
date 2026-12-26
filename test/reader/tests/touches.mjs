import { test } from './registry.mjs'

test('Alt+Left asks the app to go back and turns no page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const before = t.view().renderer.page
        const at = t.at()
        dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowLeft', altKey: true, bubbles: true, cancelable: true }))
        await t.sleep(300)
        return { sent: t.since(at).map(m => m.type), same: t.view().renderer.page === before }
    })
    assert.deepEqual(r.sent, ['back'])
    assert.ok(r.same, 'the page stayed')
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
        return t.since(at).map(m => m.type).filter(m => m !== 'jumped')
    })
    assert.deepEqual(r, ['edgeTap'])
})

test('locked, taps only turn from the edges, and nothing opens or is selected', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const canvas = document.createElement('canvas')
        Object.assign(canvas, { width: 400, height: 200 })
        canvas.getContext('2d').fillRect(0, 0, 400, 200)
        doc.body.insertAdjacentHTML('beforeend', '<p><img id="pic" width="200" height="100"></p>')
        const img = doc.getElementById('pic')
        img.src = canvas.toDataURL()
        await img.decode()
        reader.setOptions({ locked: true })
        await t.sleep(300)
        const frame = () => doc.defaultView.frameElement.getBoundingClientRect()
        const sent = async act => {
            const at = t.at()
            await act()
            await t.sleep(300)
            return t.since(at).map(m => m.type).filter(m => !['stall', 'curl'].includes(m))
        }
        // [x] and [y] as the screen has them.
        const tap = (x, y = innerHeight / 2) => sent(() => t.tap(doc, x - frame().left, y - frame().top))
        const click = target => sent(() => target.dispatchEvent(new MouseEvent('click',
            { bubbles: true, cancelable: true, clientX: innerWidth / 2 - frame().left, clientY: 200 })))
        const touch = (type, x, y) => {
            const point = new Touch({ identifier: 1, target: doc.body, clientX: x, clientY: y })
            doc.body.dispatchEvent(new TouchEvent(type, {
                bubbles: true, cancelable: true,
                touches: type === 'touchend' ? [] : [point], changedTouches: [point],
            }))
        }

        const middle = await tap(innerWidth / 2)
        const link = await click(doc.querySelector('a[href]'))
        const noteShown = !document.getElementById('note').hidden
        const picture = await click(img)
        const selected = await sent(() => t.select(doc, 'coaches'))
        const selectable = doc.defaultView.getComputedStyle(doc.querySelector('#dawn')).userSelect
        doc.getSelection().removeAllRanges()
        // Held, it asks once, and the click a mouse would send adds nothing.
        const held = await sent(async () => {
            touch('touchstart', 200, 300)
            await t.sleep(700)
            touch('touchend', 200, 300)
            doc.body.dispatchEvent(new MouseEvent('click', { bubbles: true, clientX: 200, clientY: 300 }))
        })
        const before = t.view().renderer.page
        const edge = await tap(innerWidth - 10)
        const turned = t.view().renderer.page - before

        reader.setOptions({ locked: false })
        await t.sleep(300)
        const unlocked = await tap(innerWidth / 2)
        return { middle, link, noteShown, picture, selected, selectable, held, edge, turned, unlocked }
    })
    assert.deepEqual(r, {
        middle: ['locked'], link: ['locked'], noteShown: false, picture: ['locked'],
        selected: [], selectable: 'none', held: ['locked'], edge: ['edgeTap'], turned: 1,
        unlocked: ['chrome'],
    })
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

test('scrolled, a tap at the side shows the bars and moves nothing', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', maxWidth: 200 })
        await t.until(() => t.doc(0)?.defaultView.frameElement.getBoundingClientRect().left > 100, 'the narrow column')
        const box = t.view().renderer.shadowRoot.getElementById('container')
        const top = box.scrollTop
        const at = t.at()
        // Beside the narrow column, and on it.
        document.getElementById('book').dispatchEvent(new MouseEvent('click',
            { bubbles: true, cancelable: true, clientX: 8, clientY: 400 }))
        const doc = t.doc(0)
        const frame = doc.defaultView.frameElement.getBoundingClientRect()
        await t.tap(doc, frame.width - 4, 400 - frame.top)
        await t.sleep(300)
        return {
            sent: t.since(at).map(m => m.type),
            moved: box.scrollTop - top,
        }
    })
    assert.deepEqual(r, { sent: ['chrome', 'chrome'], moved: 0 })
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
