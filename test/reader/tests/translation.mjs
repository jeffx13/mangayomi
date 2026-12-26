import { test } from './registry.mjs'

test('a translation goes under each paragraph, and the text, search and highlights stay', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false, pageTurn: 'none' })
        const doc = t.doc(0)
        const [dawn, war, again] = ['dawn', 'war', 'again'].map(id => doc.getElementById(id))
        const highlight = async select => {
            const at = t.at()
            select()
            await t.until(() => !t.menu().hidden, 'the menu')
            t.press('Highlight')
            await t.until(() => t.since(at, 'annotation')[0], 'the highlight')
            reader.hideMenu()
            await t.sleep(400)
        }
        // One in a paragraph that translations push down, one over two of them.
        await highlight(() => t.select(doc, 'came back'))
        await highlight(() => {
            const range = doc.createRange()
            range.setStart(dawn.firstChild, 4)
            range.setEnd(war.firstChild, 10)
            doc.getSelection().removeAllRanges()
            doc.getSelection().addRange(range)
        })
        const hits = async () => {
            const at = t.at()
            await reader.search('coaches')
            return t.since(at, 'searchResults').flatMap(m => m.items.map(i => i.cfi))
        }
        const found = await hits()
        reader.clearSearch()
        const text = doc.body.textContent
        const height = again.getBoundingClientRect().height
        t.translator()
        t.translate()
        await t.until(() => again.hasAttribute('data-mg-tr'), 'the translations', 8000)
        await t.sleep(300)
        const after = doc.defaultView.getComputedStyle(dawn, '::after')
        const words = t.select(doc, 'came back').getClientRects()[0]
        doc.getSelection().removeAllRanges()
        const overlayer = t.contents().find(c => c.index === 0).overlayer
        const hit = (x, y) => !!overlayer.hitTest({ x, y })[0]
        const box = dawn.getBoundingClientRect()
        const result = {
            content: after.content,
            heading: doc.querySelector('h1').hasAttribute('data-mg-tr'),
            text: doc.body.textContent === text,
            found, then: await hits(),
            grew: again.getBoundingClientRect().height > height * 1.5,
            onWords: hit(words.left + 3, words.top + words.height / 2),
            // Between the two paragraphs' words lies the first one's translation.
            onTranslation: hit(box.left + 20, box.bottom - 6),
        }
        reader.clearSearch()
        t.translate(false)
        result.off = !doc.querySelector('[data-mg-tr]') && again.getBoundingClientRect().height === height
        return result
    })
    assert.match(r.content, /^"TR The coaches left London/)
    assert.equal(r.heading, false, 'a heading is left alone')
    assert.ok(r.text, 'the book keeps its text')
    assert.ok(r.found.length > 2)
    assert.deepEqual(r.then, r.found, 'the same places')
    assert.ok(r.grew, 'the translation takes room')
    assert.ok(r.onWords, 'the highlight goes with its words')
    assert.equal(r.onTranslation, false, 'no highlight on a translation')
    assert.ok(r.off, 'switched off, the page is as before')
})

for (const view of ['paged', 'scrolled']) {
    test(`a translation that arrives does not move the line being read, ${view}`, async (page, assert) => {
        const r = await page.evaluate(async view => {
            t.translate(false)
            reader.setOptions({ view, pageTurn: 'none' })
            await t.sleep(300)
            const renderer = t.view().renderer
            await t.goToSection('c2', 0.5)
            await t.sleep(600)
            // Paged, a repeated jump leaves the paginator holding a share of the chapter.
            if (view === 'scrolled') renderer.containerPosition += 11
            else await t.goToSection('c2', 0.5)
            await t.sleep(800)
            const range = t.view().lastLocation.range.cloneRange()
            const before = t.startOf(range)
            t.translator(line => `${line} ${line}`)
            t.translate()
            const doc = t.doc(1)
            await t.until(() => doc.querySelector('[data-mg-tr]'), 'the translations', 8000)
            await t.sleep(800)
            return { before, after: t.startOf(range), shown: doc.querySelectorAll('[data-mg-tr]').length }
        }, view)
        const told = `${view}: ${JSON.stringify(r)}`
        assert.ok(r.shown > 2, told)
        assert.ok(Math.abs(r.after.x - r.before.x) <= 2 && Math.abs(r.after.y - r.before.y) <= 2, told)
    })
}

test('only what is about to be read is translated, and what failed again on the next page', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ pageTurn: 'none' })
        await t.goToSection('c2')
        await t.sleep(600)
        const asked = t.translator(() => null)
        t.translate()
        await t.sleep(1200)
        const first = asked.filter(m => !m.cached).map(m => m.lines)
        const saved = asked.filter(m => m.cached)
        await reader.next()
        await t.sleep(1200)
        const all = asked.filter(m => !m.cached).map(m => m.lines)
        return { order: asked[0].cached, saved: saved.length, first, all, total: t.doc(1).querySelectorAll('p').length }
    })
    assert.ok(r.order && r.saved >= 1, 'the saved ones are looked for first')
    assert.equal(r.first.length, 1, 'not asked again on the same page')
    assert.ok(r.first[0].length > 2 && r.first[0].length < r.total / 2, `${r.first[0].length} of ${r.total}`)
    assert.equal(r.all.length, 2, 'asked again on the next one')
    assert.ok(r.all[1].some(line => r.first[0].includes(line)), 'what failed')
})

test('verse and lists are translated line by line, saved lines are not asked for, and errors stay', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        doc.getElementById('dawn').insertAdjacentHTML('beforebegin',
            '<p id="verse">Roses are red,<br/>violets are blue.</p><ul><li id="item">One thing</li></ul>'
            + '<p id="same">Left as it is.</p>')
        const kept = line => line === 'violets are blue.' || line === 'Left as it is.' ? '' : null
        const asked = t.translator(line => kept(line) ?? `TR ${line}`,
            line => line === 'One thing' ? 'saved one' : null)
        t.translate()
        const shown = id => doc.getElementById(id).getAttribute('data-mg-tr')
        await t.until(() => shown('verse') && shown('item'), 'the translations', 8000)
        const lines = asked.filter(m => !m.cached).flatMap(m => m.lines)
        const result = { verse: shown('verse'), item: shown('item'), same: shown('same'), lines }
        // A web chapter that did not load.
        t.translate(false)
        await t.sleep(400)
        const later = t.translator()
        t.translate()
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const error = await t.until(() => t.doc(0)?.querySelector('p.mg-error'), 'the error')
        await t.sleep(800)
        result.error = !!t.doc(0).querySelector('[data-mg-tr]') || later.some(m => m.lines.includes(error.textContent))
        return result
    })
    assert.equal(r.verse, 'TR Roses are red,\nviolets are blue.')
    assert.equal(r.item, 'saved one')
    assert.equal(r.same, null, 'in the reader\'s language already')
    assert.ok(r.lines.includes('Roses are red,') && !r.lines.includes('One thing'), r.lines.slice(0, 5).join(' | '))
    assert.equal(r.error, false)
})
