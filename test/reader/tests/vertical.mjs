import { test } from './registry.mjs'

const openAs = async (page, url, options, position) => page.evaluate(async (url, options, position) => {
    const at = t.at()
    await reader.open({ url, options, position })
    await t.until(() => t.since(at, 'relocate').length, 'a place')
    await t.sleep(300)
    const doc = t.doc(0) ?? t.contents()[0].doc
    const opened = t.since(at, 'opened')[0]
    return {
        takes: opened.takesVertical, vertical: opened.vertical, dir: opened.dir,
        mode: getComputedStyle(doc.body).writingMode,
        upright: [...doc.querySelectorAll('mg-tcy')].slice(0, 2).map(x => x.textContent),
    }
}, url, options, position)

test('a Chinese book is written down the page, and its places hold either way', async (page, assert) => {
    const across = await openAs(page, '/book/chinese.epub', {})
    assert.equal(across.takes, true)
    assert.equal(across.vertical, false)
    assert.equal(across.mode, 'horizontal-tb')
    const made = await page.evaluate(async () => {
        const range = t.select(t.doc(0), '数灯', 1)
        const cfi = t.view().getCFI(0, range)
        t.doc(0).getSelection().removeAllRanges()
        return cfi
    })
    const down = await openAs(page, '/book/chinese.epub', { vertical: true })
    assert.equal(down.mode, 'vertical-rl')
    assert.equal(down.dir, 'rtl')
    assert.equal(down.vertical, false)
    assert.deepEqual(down.upright, ['12', '19'])
    const r = await page.evaluate(async cfi => {
        const words = () => {
            const { index, anchor } = t.view().resolveCFI(cfi)
            return anchor(t.doc(index)).toString()
        }
        reader.addAnnotation({ id: 'h', kind: 'highlight', cfi, color: 'yellow' })
        await t.sleep(200)
        // A figure wrapped up counts as the text it was.
        const there = words()
        const full = t.view().getCFI(0, t.select(t.doc(0), '盏', 1))
        t.doc(0).getSelection().removeAllRanges()
        const from = t.view().lastLocation.fraction
        const at = t.at()
        // Its pages follow each other to the left.
        dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowLeft' }))
        await t.until(() => t.since(at, 'relocate').length, 'the next page')
        return { there, full, on: t.view().lastLocation.fraction > from }
    }, made)
    assert.equal(r.there, '数灯')
    assert.equal(r.on, true)
    await openAs(page, '/book/chinese.epub', {})
    const back = await page.evaluate(cfi => {
        const { index, anchor } = t.view().resolveCFI(cfi)
        const range = anchor(t.doc(index))
        return range.toString()
    }, r.full)
    assert.equal(back, '盏')
})

test('a book written down the page by itself is shown so, or laid across', async (page, assert) => {
    const own = await openAs(page, '/book/down.epub', {})
    assert.equal(own.vertical, true)
    assert.equal(own.mode, 'vertical-rl')
    const across = await openAs(page, '/book/down.epub', { horizontal: true })
    assert.equal(across.vertical, true)
    assert.equal(across.mode, 'horizontal-tb')
    const english = await openAs(page, '/book/test.epub', { vertical: true })
    assert.equal(english.takes, false)
    assert.equal(english.mode, 'horizontal-tb')
})
