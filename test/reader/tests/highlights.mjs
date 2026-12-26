import { test } from './registry.mjs'

/** Highlights [text] in chapter one from the menu; the annotation sent. */
const highlightIn = async (page, text) => page.evaluate(async text => {
    reader.setOptions({ instantLookup: false })
    t.select(t.doc(0), text)
    await t.until(() => !t.menu().hidden, 'the menu')
    const at = t.at()
    t.press('Highlight')
    return t.until(() => t.since(at, 'annotation')[0]?.annotation, 'the highlight')
}, text)

test('a highlight longer than a thousand characters is kept whole', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ instantLookup: false })
        const doc = t.doc(0)
        const first = doc.getElementById('long'), last = doc.getElementById('runon')
        const range = doc.createRange()
        range.setStartBefore(first)
        range.setEndAfter(last)
        await t.view().renderer.scrollToAnchor(range)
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

/** `t.openChapter(body)`; `t.live()` and `t.where(key)` tell its marks. */
