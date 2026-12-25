import { test } from './registry.mjs'

test("a book's illustrations are found in order, without its ornaments", async (page, assert) => {
    const r = await page.evaluate(async () => {
        let at = t.at()
        await reader.open({ url: '/book/pictures.epub' })
        await t.until(() => t.since(at, 'relocate')[0], 'the book')
        at = t.at()
        await reader.pictures()
        const found = t.since(at, 'picture')
        const sizes = []
        for (const { thumb } of found) {
            const image = new Image()
            image.src = `data:image/jpeg;base64,${thumb}`
            await image.decode()
            sizes.push(`${image.naturalWidth}x${image.naturalHeight}`)
        }
        const whole = new Image()
        whole.src = `data:image/png;base64,${await reader.picture(1)}`
        await whole.decode()
        // The place of the second is where the book shows it.
        at = t.at()
        await reader.goTo(found[1].cfi)
        const shown = await t.until(() => {
            const el = t.doc(1)?.querySelector('image')
            if (!el) return null
            const frame = el.ownerDocument.defaultView.frameElement.getBoundingClientRect()
            const box = el.getBoundingClientRect()
            const x = frame.left + box.left + box.width / 2
            return x > 0 && x < innerWidth
        }, 'the picture on the screen')
        return { sizes, whole: `${whole.naturalWidth}x${whole.naturalHeight}`, shown, done: t.since(0, 'picturesDone')[0] }
    })
    assert.deepEqual(r.sizes, ['360x240', '216x360'])
    assert.equal(r.whole, '1200x2000', 'an SVG is drawn large for the viewer')
    assert.ok(r.shown)
    assert.equal(r.done.all, true)
})

test('a web novel shows the pictures of the chapters loaded, until asked for all', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const drawn = colour => {
            const c = Object.assign(document.createElement('canvas'), { width: 200, height: 150 })
            Object.assign(c.getContext('2d'), { fillStyle: colour }).fillRect(0, 0, 100, 100)
            return c.toDataURL()
        }
        const pictures = { 0: drawn('#c00'), 6: drawn('#00c') }
        const asked = []
        globalThis.__answer = m => {
            if (m.type !== 'section') return null
            asked.push(m.index)
            const picture = pictures[m.index] ? `<p><img src="${pictures[m.index]}"></p>` : ''
            return `<!DOCTYPE html><html><body>${picture}<p>${'word '.repeat(3000)}</p></body></html>`
        }
        let at = t.at()
        await reader.open({ sections: Array.from({ length: 8 }, (_, i) => ({ title: `${i}` })), title: 'Web', language: 'en' })
        await t.until(() => t.since(at, 'relocate')[0], 'the first page')
        await t.sleep(400)
        const before = asked.length
        at = t.at()
        await reader.pictures()
        const loaded = { found: t.since(at, 'picture').length, fetched: asked.length - before, all: t.since(at, 'picturesDone')[0].all }
        at = t.at()
        await reader.pictures(true)
        const every = { found: t.since(at, 'picture').length, all: t.since(at, 'picturesDone')[0].all }
        return { loaded, every }
    })
    assert.deepEqual(r.loaded, { found: 1, fetched: 0, all: false })
    assert.deepEqual(r.every, { found: 2, all: true })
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
            await t.until(() => t.since(at).filter(m => m.type === 'pinch').length === 2, 'the end')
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
        // The viewer shows no SVG: it gets a drawing of it, a PNG.
        const shape = '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="200"/>'
        img.src = URL.createObjectURL(new Blob([shape], { type: 'image/svg+xml' }))
        await img.decode()
        const drawn = (await tapMiddle()).data
        // As tall as the page, it counts as the page.
        img.style.cssText = `width: ${innerWidth * 0.9}px; height: ${innerHeight * 0.8}px; max-height: none`
        const fingers = value => Object.defineProperty(navigator, 'maxTouchPoints', { value, configurable: true })
        fingers(0)
        const clicked = (await tapMiddle()).type
        fingers(5)
        const full = (await tapMiddle()).type
        return {
            mid, width: innerWidth, height: innerHeight, small, wide, clicked, full, drawn: drawn.slice(0, 5),
            tapped: { ...tapped, data: !!tapped.data },
        }
    })
    // A tap opens it whole.
    assert.deepEqual(r.tapped, { type: 'image', data: true })
    assert.equal(r.drawn, 'iVBOR')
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
    // Shown 600 wide and centered, being less tall than the page.
    assert.ok(Math.abs(scale - 1.5) < 0.01, `${scale}`)
    assert.ok(Math.abs(y - r.height / 2) < 1, `${y}`)
    // No gap along either side.
    assert.ok(x - 300 <= 0.5 && x + 300 >= r.width - 0.5, `${x}`)
    for (const { left, after } of [r.small, r.wide]) assert.deepEqual([left, after], [false, ''])
})
