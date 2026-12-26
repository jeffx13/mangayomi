import { chapterHelpers } from './helpers.mjs'
import { test } from './registry.mjs'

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

test('a lookup takes the paragraph around the word, at most 1200 characters of whole words', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        const many = 'Filler words go here. '.repeat(100)
        const doc = await t.openChapter(`<p>Short one. The second.</p><p>${many}The needle is here. ${many}</p>`)
        const ask = async text => {
            const at = t.at()
            t.select(doc, text)
            const { paragraph } = await t.until(() => t.since(at, 'lookup')[0], 'the card')
            reader.hideMenu()
            reader.endLookup()
            return paragraph
        }
        return { short: await ask('second'), long: await ask('needle') }
    })
    assert.equal(r.short, 'Short one. The second.')
    assert.ok(r.long.includes('The needle is here.'), r.long)
    assert.ok(r.long.length > 1100 && r.long.length <= 1200, String(r.long.length))
    assert.ok(/^(Filler|words|go|here)\b/.test(r.long) && /(Filler|words|go|here\.)$/.test(r.long), 'whole words')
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

test('meanings stand over the page without changing its text or places', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const text = 'Nobody on the quay looked up, and the tide had turned.'
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><h1>Quay</h1><p>${text}</p></body></html>`
            : m.type === 'gloss'
                ? Object.fromEntries(m.words.map(w => [w.key, /quay|tide/.test(w.word) ? '词' : ''])) : null
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        await t.until(() => t.doc(0)?.querySelector('p'), 'the chapter')
        const cfiOf = () => t.view().getCFI(0, t.select(t.doc(0), 'tide', 0))
        const before = cfiOf()
        t.doc(0).getSelection().removeAllRanges()
        const html = t.doc(0).body.innerHTML
        reader.setOptions({ gloss: 3000 })
        const drawn = () => [...t.contents()[0].overlayer.element.querySelectorAll('text')]
        await t.until(() => drawn().length, 'the meanings')
        const after = cfiOf()
        t.doc(0).getSelection().removeAllRanges()
        const taller = parseFloat(t.doc(0).defaultView.getComputedStyle(t.doc(0).querySelector('p')).lineHeight)
            / parseFloat(t.doc(0).defaultView.getComputedStyle(t.doc(0).querySelector('p')).fontSize)
        const on = drawn().map(x => x.textContent)
        const same = t.doc(0).body.innerHTML === html
        reader.setOptions({ gloss: 0 })
        return { before, after, on, same, taller, off: drawn().length }
    })
    assert.equal(r.after, r.before)
    // The heading's word has none.
    assert.deepEqual(r.on, ['词', '词'])
    assert.equal(r.same, true)
    assert.ok(r.taller > 2)
    assert.equal(r.off, 0)
})

test('a book in another language gets no meanings', async (page, assert) => {
    const drawn = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? '<!DOCTYPE html><html><body><p>the quay and the tide</p></body></html>'
            : m.type === 'gloss' ? Object.fromEntries(m.words.map(w => [w.key, '词'])) : null
        await reader.open({ sections: [{ title: 'Un' }], title: 'Web', language: 'fr' })
        await t.until(() => t.doc(0)?.querySelector('p'), 'the chapter')
        reader.setOptions({ gloss: 3000 })
        await t.sleep(300)
        return t.contents()[0].overlayer.element.querySelectorAll('text').length
    })
    assert.equal(drawn, 0)
})
