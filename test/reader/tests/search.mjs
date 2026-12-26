import { chapterHelpers } from './helpers.mjs'
import { test } from './registry.mjs'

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

test('a web search reads the downloaded chapters and leaves the others to their source', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const asked = []
        globalThis.__answer = m => {
            if (m.type !== 'section') return null
            asked.push(m.index)
            return `<!DOCTYPE html><html><body><p>Chapter ${m.index}: coaches.</p></body></html>`
        }
        await reader.open({ sections: Array.from({ length: 9 }, (_, i) => ({ title: `${i}` })), title: 'Web', language: 'en' })
        await t.until(() => t.doc(0), 'the chapter')
        const at = t.at()
        await reader.search('coaches', false, [6])
        return { hits: t.since(at, 'searchResults').map(m => m.index), asked, done: t.since(at, 'searchDone')[0].all }
    })
    assert.ok(r.hits.includes(0) && r.hits.includes(6) && !r.hits.includes(8), `${r.hits}`)
    assert.ok(!r.asked.includes(8), `${r.asked}`)
    assert.equal(r.done, false)
})

test('a chapter its source did not give is named, and its error page is not searched', async (page, assert) => {
    const r = await page.evaluate(async () => {
        let broken = true
        globalThis.__answer = m => m.type !== 'section' ? null
            : broken && [3, 5].includes(m.index) ? Promise.reject(new Error('no coaches'))
            : `<!DOCTYPE html><html><body><p>Chapter ${m.index}: coaches.</p></body></html>`
        await reader.open({ sections: Array.from({ length: 7 }, (_, i) => ({ title: `${i}` })), title: 'Web', language: 'en' })
        await t.until(() => t.doc(0), 'the chapter')
        const looked = async () => {
            const at = t.at()
            await reader.search('coaches', true)
            return { hits: t.since(at, 'searchResults').map(m => m.index), failed: t.since(at, 'searchDone')[0].failed }
        }
        const first = await looked()
        broken = false
        return { first, again: await looked() }
    })
    assert.deepEqual(r.first, { hits: [0, 1, 2, 4, 6], failed: [3, 5] })
    assert.deepEqual(r.again, { hits: [0, 1, 2, 3, 4, 5, 6], failed: [] })
})

test('the text up to the page, and a search bounded by it, stop where the page does', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const bodies = ['Ann came.', 'Then Ann left.', 'Ann returned.']
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>${bodies[m.index]}</p></body></html>` : null
        await reader.open({ sections: bodies.map((_, i) => ({ title: `${i}` })), title: 'Web', language: 'en' })
        await t.until(() => t.doc(0), 'the chapter')
        await t.goToSection('1', 0)
        await t.until(() => t.view().lastLocation?.section.current === 1, 'the second chapter')
        const end = reader.pageEnd()
        const story = await reader.storyText(true)
        const at = t.at()
        await reader.search('Ann', true, [], end)
        return { story, hits: t.since(at, 'searchResults').map(m => m.index) }
    })
    assert.equal(r.story.index, 1)
    assert.deepEqual(r.story.sections, [[1, 'Then Ann left.', 'Then Ann left.'.length]])
    assert.deepEqual(r.hits, [0, 1])
})
