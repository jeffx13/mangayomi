import { chapterHelpers } from './helpers.mjs'
import { test } from './registry.mjs'

const voiceHelpers = () => {
    const spoken = doc => [...doc.querySelectorAll('h1, p')]
        .filter(p => !p.closest('aside')).map(p => {
            const copy = p.cloneNode(true)
            for (const ref of copy.querySelectorAll('a[*|type~="noteref"], a[epub\\:type]')) ref.remove()
            return copy.textContent.replace(/\s+/g, ' ').trim()
        })
    t.voice = {
        say: async (index, i, word) => {
            const doc = await t.view().book.sections[index].createDocument()
            const units = spoken(doc)
            const before = units.slice(0, i).map(u => `${u} `).join('')
            const text = units[i]
            const at = word ? text.indexOf(word) : -1
            return reader.ttsMark(index, text, before.length, before.slice(-100), at, word ? at + word.length : -1)
        },
        shown: () => {
            for (const { overlayer } of t.contents()) {
                const mark = overlayer?.element.querySelectorAll('g') ?? []
                for (const g of mark) {
                    if (Number(g.style.opacity) !== 0.55) continue
                    const r = g.getBoundingClientRect()
                    const x = r.left + r.width / 2, y = r.top + r.height / 2
                    return x >= 0 && x < innerWidth && y >= 44 && y < innerHeight - 40
                }
            }
            return false
        },
    }
}

test('read aloud marks the right one of a repeated line', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p id="a">Go on.</p><p>Stop.</p><p id="b">Go on.</p><p id="c">Go on.</p>')
        const at = (start, before) => reader.ttsMark(0, 'Go on.', start, before) && t.where('mg-tts')
        return {
            // By its place in the section's text,
            placed: [at(0, ''), at(13, 'Go on. Stop. '), at(20, 'Go on. Stop. Go on. ')],
            // or by the text before it, where the app's text ran longer.
            shifted: [at(33, 'Stop. '), at(40, 'Stop. Go on. ')],
            live: t.live(),
        }
    })
    assert.deepEqual(r, { placed: ['a', 'b', 'c'], shifted: ['b', 'c'], live: { 'mg-tts': 'Go on.' } })
})

test('read aloud marks lines split by br, and text sitting in a div', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<p id="p">First line<br>Second line<br/>
            Third line</p><div id="d">Loose start<p>Inside</p>Loose end</div><p>Tail</p>`)
        const marked = text => reader.ttsMark(0, text, 0) && t.live()['mg-tts']
        return {
            lines: ['First line', 'Second line', 'Third line'].map(marked),
            loose: ['Loose start', 'Inside', 'Loose end'].map(marked),
            // A block boundary is a space in the text, not nothing.
            across: marked('Loose end Tail'),
            glued: reader.ttsMark(0, 'Loose endTail', 0),
        }
    })
    assert.deepEqual(r.lines, ['First line', 'Second line', 'Third line'])
    assert.deepEqual(r.loose, ['Loose start', 'Inside', 'Loose end'])
    assert.match(r.across, /^Loose end\s*Tail$/)
    assert.equal(r.glued, false)
})

test('read aloud marks a unit that crosses em, a and ruby', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<p id="p">An <em>emphatic</em> <a href="#x">linked</a>, <b>bold</b>
            and <ruby>漢<rp>(</rp><rt>かん</rt><rp>)</rp></ruby>字 end.</p>`)
        const text = 'An emphatic linked, bold and 漢字 end.'
        const ok = reader.ttsMark(0, text, 0)
        const live = t.live()['mg-tts']
        reader.ttsMark(0, text, 0, '', 3, 11)
        return { ok, live, word: t.live()['mg-tts-word'] }
    })
    assert.ok(r.ok)
    assert.equal(r.live.replace(/\s+/g, ' '), 'An emphatic linked, bold and 漢(かん)字 end.', 'the range still spans the readings')
    assert.equal(r.word, 'emphatic')
})

test('read aloud marks a word at the start, middle and end of a unit', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>Before.</p><p id="u">Alpha beta gamma delta.</p>')
        const text = 'Alpha beta gamma delta.'
        const word = (s, e) => {
            reader.ttsMark(0, text, 8, 'Before. ', s, e)
            return t.live()
        }
        return {
            start: word(0, 5), middle: word(6, 10), end: word(17, 23),
            // The whole unit stays marked while the word moves.
            none: word(-1, -1), past: word(17, 99),
            nodes: t.overlayer.element.querySelectorAll('g').length,
        }
    })
    assert.deepEqual(r.start, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'Alpha' })
    assert.deepEqual(r.middle, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'beta' })
    assert.deepEqual(r.end, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'delta.' })
    assert.deepEqual(r.none, { 'mg-tts': 'Alpha beta gamma delta.' })
    assert.deepEqual(r.past, { 'mg-tts': 'Alpha beta gamma delta.', 'mg-tts-word': 'delta.' })
    assert.equal(r.nodes, 2, 'one drawing for the unit, one for the word')
})

test('ttsMark says no, and clears, for a section not loaded or text not there', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>Only this.</p>')
        const out = { yes: reader.ttsMark(0, 'Only this.', 0, '', 0, 4), live: t.live() }
        out.absent = reader.ttsMark(0, 'Not here.', 0)
        out.afterAbsent = t.live()
        reader.ttsMark(0, 'Only this.', 0)
        out.unloaded = reader.ttsMark(5, 'Only this.', 0)
        out.afterUnloaded = t.live()
        reader.ttsMark(0, 'Only this.', 0, '', 0, 4)
        reader.ttsClear()
        out.cleared = t.live()
        out.empty = reader.ttsMark(0, '', 0)
        return out
    })
    assert.equal(r.yes, true)
    assert.deepEqual(r.live, { 'mg-tts': 'Only this.', 'mg-tts-word': 'Only' })
    assert.equal(r.absent, false)
    assert.deepEqual(r.afterAbsent, {})
    assert.equal(r.unloaded, false)
    assert.deepEqual(r.afterUnloaded, {})
    assert.deepEqual(r.cleared, {})
    assert.equal(r.empty, false)
})

test('moving the word reuses the section index and the unit mark', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter('<p>One two three four five.</p><p>Six seven eight.</p>')
        const before = reader.ttsStats().indexes
        const text = 'One two three four five.'
        let marks = 0
        const add = t.overlayer.add
        t.overlayer.add = (key, ...rest) => {
            if (key === 'mg-tts') marks++
            return add(key, ...rest)
        }
        for (const [s, e] of [[-1, -1], [0, 3], [4, 7], [8, 13], [14, 18], [19, 23]]) reader.ttsMark(0, text, 0, '', s, e)
        const sameUnit = { indexes: reader.ttsStats().indexes - before, marks }
        reader.ttsMark(0, 'Six seven eight.', 24, text, 0, 3)
        const nextUnit = { indexes: reader.ttsStats().indexes - before, marks }
        reader.ttsClear()
        reader.ttsMark(0, text, 0)
        return { sameUnit, nextUnit, afterClear: reader.ttsStats().indexes - before }
    })
    assert.deepEqual(r.sameUnit, { indexes: 1, marks: 1 })
    assert.deepEqual(r.nextUnit, { indexes: 1, marks: 2 })
    assert.equal(r.afterClear, 1, 'a unit in the same document, not another index')
})

test('read aloud leaves out what the app does not speak', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const r = await page.evaluate(async () => {
        await t.openChapter(`<aside id="x">Sidebar words.</aside>
            <p id="n">Nobody spoke of the war<a epub:type="noteref" href="#f">1</a>, nor of peace<sup><a href="#g">2</a></sup>.</p>
            <figure><img alt="" src="data:,"><figcaption>A caption.</figcaption></figure>
            <p id="r"><ruby>漢<rp>(</rp><rt>かん</rt><rp>)</rp></ruby>字 end.</p>
            <p id="s">Last<span role="doc-pagebreak">47</span> line.</p>`)
        const found = text => reader.ttsMark(0, text, 0)
        const out = {
            note: found('Nobody spoke of the war, nor of peace.'),
            ruby: found('漢字 end.'),
            page: found('Last line.'),
            sidebar: found('Sidebar words.'),
            caption: found('A caption.'),
            withNote: found('Nobody spoke of the war1, nor of peace2.'),
        }
        // The first spoken text on the screen is not the sidebar's.
        out.top = reader.textAt().after.slice(0, 41)
        return out
    })
    assert.deepEqual(r, {
        note: true, ruby: true, page: true, sidebar: false, caption: false, withNote: false,
        top: 'Nobody spoke of the war, nor of peace. 漢字',
    })
})

test('textAt gives the text from the first visible character', async (page, assert) => {
    const r = await page.evaluate(async () => {
        await t.sleep(100)
        const top = reader.textAt()
        await t.goToSection(0, 0.5)
        await t.sleep(300)
        const mid = reader.textAt()
        // What textAt says starts the screen can be found and is on it.
        const found = reader.ttsMark(mid.index, mid.after.slice(0, 40), 0, mid.before)
        const marked = t.contents()[0].overlayer.element.querySelectorAll('g').length
        return { top, mid, found, marked }
    })
    assert.equal(r.top.index, 0)
    assert.equal(r.top.before, '')
    assert.match(r.top.after, /^Chapter One The coaches left London at dawn, and by noon/)
    assert.equal(r.top.after.length, 200)
    assert.equal(r.mid.index, 0)
    assert.equal(r.mid.before.length, 100)
    assert.equal(r.mid.after.length, 200)
    assert.equal(r.found, true)
    assert.equal(r.marked, 1)
})

test('Read aloud in the menu sends where the selection starts', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const plain = () => {
            t.select(t.doc(0), 'travellers had reached')
            return t.until(() => !t.menu().hidden, 'the menu').then(() => t.buttons())
        }
        const without = await plain()
        t.doc(0).getSelection().removeAllRanges()
        await t.until(() => t.menu().hidden, 'the menu to go')
        reader.setOptions({ labels: { readAloud: 'Read aloud' } })
        const buttons = await plain()
        const at = t.at()
        t.press('Read aloud')
        const sent = t.since(at, 'readFrom')
        return {
            without, buttons, sent, hidden: t.menu().hidden,
            collapsed: t.doc(0).getSelection().isCollapsed,
        }
    })
    assert.ok(!r.without.includes('Read aloud'))
    assert.deepEqual(r.buttons.at(-1), 'Read aloud')
    assert.equal(r.sent.length, 1)
    const [sent] = r.sent
    assert.equal(sent.index, 0)
    assert.match(sent.before, /by noon the $/)
    assert.match(sent.after, /^travellers had reached Bath\. Nobody on the road spoke of the war, though/)
    assert.ok(sent.before.length <= 100 && sent.after.length === 200)
    assert.ok(r.hidden && r.collapsed, 'the menu and selection close')
})

/** Gives the page `t.voice`: says a paragraph as the app would, and whether it shows. */

test('the page goes with the voice, turning only when its word is off the screen', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const view of ['paged', 'scrolled']) {
        const r = await page.evaluate(async view => {
            reader.setOptions({ view })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            reader.ttsClear()
            await t.goToSection(0, 0)
            await t.sleep(1000)
            let scrolls = 0
            const renderer = t.view().renderer
            const scroll = renderer.scrollToAnchor.bind(renderer)
            renderer.scrollToAnchor = (...a) => { scrolls++; return scroll(...a) }
            const last = t.doc(0).querySelectorAll('h1, body > p').length - 1
            const at = t.at()
            await t.voice.say(0, 1, 'London')
            const first = { scrolls, shown: t.voice.shown() }
            await t.voice.say(0, last, 'zephyr')
            await t.until(t.voice.shown, 'the word on screen')
            await t.sleep(200)
            const then = scrolls
            for (let i = 0; i < 5; i++) {
                await t.voice.say(0, last, 'zephyr')
                await t.sleep(20)
            }
            return { first, then, after: scrolls, shown: t.voice.shown(), away: t.since(at, 'ttsAway') }
        }, view)
        assert.deepEqual(r, {
            first: { scrolls: 0, shown: true }, then: 1, after: 1, shown: true, away: [],
        }, view)
    }
})

test('the last words of a scrolled chapter are brought onto the screen', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', continuous: false })
        await t.until(() => t.view().renderer.scrolled && t.doc(0), 'the layout')
        await t.goToSection(1, 0)
        await t.until(() => t.doc(1), 'chapter two')
        await t.sleep(1000)
        const units = t.doc(1).querySelectorAll('h1, body > p')
        const end = units[units.length - 1].textContent.split(/\s+/).at(-1)
        const at = t.at()
        await t.voice.say(1, units.length - 1, end)
        await t.sleep(800)
        return { shown: t.voice.shown(), away: t.since(at, 'ttsAway') }
    })
    assert.deepEqual(r, { shown: true, away: [] })
})

test('a fixed-layout book, its pages drawn smaller, goes with the voice', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/fixed.epub' })
        await t.until(() => t.since(at, 'opened')[0], 'the book')
        const page = await t.until(() => t.contents().find(c => c.index === 0), 'the page')
        await t.sleep(900)
        const from = t.at()
        const away = () => t.since(from, 'ttsAway').map(m => m.away)
        const index = () => t.view().renderer.index
        await t.voice.say(0, 1, 'Bath')
        // In the page's own size the word is off the screen's right edge.
        const beyond = t.select(page.doc, 'Bath').getBoundingClientRect().left > innerWidth
        page.doc.getSelection().removeAllRanges()
        await reader.next()
        await t.until(() => away().length === 1, 'the page to say it left')
        await reader.prev()
        await t.until(() => away().length === 2, 'the page to say it is back')
        await t.sleep(900)
        // On to the next page, then to the other one of the same spread.
        const pages = []
        for (const i of [1, 2]) {
            await t.voice.say(i, 0, 'Chapter')
            await t.until(() => index() === i, `page ${i}`, 2000).catch(() => null)
            await t.sleep(100)
            pages.push(index())
        }
        return { beyond, pages, away: away() }
    })
    assert.deepEqual(r, { beyond: true, pages: [1, 2], away: [true, false] })
})

for (const view of ['paged', 'scrolled']) {
    test(`reading from the top of a page leaves the page where it is, ${view}`, async (page, assert) => {
        await page.evaluate(voiceHelpers)
        const r = await page.evaluate(async view => {
            reader.setOptions({ view, insets: { top: 60, bottom: 60 } })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            await t.goToSection(0, 0)
            const out = []
            for (let i = 0; i < 4; i++) {
                await reader.next()
                // Longer than the voice waits after a turn before it follows.
                await t.sleep(900)
                const { index, before, after } = reader.textAt()
                const at = t.at()
                reader.ttsMark(index, after.slice(0, 60), 0, before, 0, after.search(/\s|$/))
                const shown = t.voice.shown()
                await t.sleep(400)
                out.push([shown, t.voice.shown(), t.since(at, 'relocate').length, t.since(at, 'ttsAway').length])
                reader.ttsClear()
            }
            return out
        }, view)
        assert.deepEqual(r, Array(4).fill([true, true, 0, 0]), view)
    })
}

for (const view of ['paged', 'scrolled']) {
    test(`a page turned away from the voice stays, until the voice or the reader comes back, ${view}`, async (page, assert) => {
        await page.evaluate(voiceHelpers)
        const r = await page.evaluate(async view => {
            reader.setOptions({ view })
            await t.until(() => t.view().renderer.scrolled === (view === 'scrolled') && t.doc(0), 'the layout')
            await t.goToSection(0, 0)
            await t.voice.say(0, 1, 'London')
            const turn = async () => {
                for (let i = 0; i < 2; i++) { await reader.next(); await t.sleep(400) }
            }
            const at = t.at()
            const away = () => t.since(at, 'ttsAway').map(m => m.away)
            await turn()
            await t.until(() => away().length, 'the page to say it left')
            await t.sleep(900)
            await t.voice.say(0, 1, 'noon')
            await t.voice.say(0, 2, 'Nobody')
            await t.sleep(300)
            const out = { left: away(), stayed: !t.voice.shown() }
            reader.ttsFollow()
            await t.until(t.voice.shown, 'the page to come back')
            out.back = away()
            // Away again, and the voice arrives where the reader is.
            await turn()
            await t.until(() => away().length === 3, 'the page to say it left again')
            const here = reader.textAt().after.slice(0, 30)
            reader.ttsMark(0, here, 0, reader.textAt().before, 0, 8)
            out.met = away()
            return out
        }, view)
        assert.deepEqual(r, { left: [true], stayed: true, back: [true, false], met: [true, false, true, false] }, view)
    })
}

test('the page opens the chapter the voice goes on to, unless it was turned away', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        await t.voice.say(0, 1, 'London')
        await t.sleep(900)
        const section = () => t.since(0, 'relocate').at(-1).index
        const found = await t.voice.say(2, 1, 'road')
        await t.until(() => section() === 2 && t.voice.shown(), 'chapter three')
        const out = { found, at: section() }
        await t.goToSection(0, 0)
        await t.until(() => t.since(0, 'ttsAway').at(-1)?.away, 'the page to say it left')
        await t.sleep(900)
        await t.voice.say(1, 0, 'Two')
        await t.sleep(300)
        out.stayed = section()
        reader.ttsFollow()
        // The place reported, and so saved, is the voice's chapter.
        await t.until(() => section() === 1 && t.voice.shown(), 'chapter two')
        return out
    })
    assert.deepEqual(r, { found: false, at: 2, stayed: 0 })
})

test('the voice does not turn the page under a menu, a card or a finger', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        const last = t.doc(0).querySelectorAll('h1, body > p').length - 1
        const doc = t.doc(0)
        await t.voice.say(0, 1, 'London')
        t.select(doc, 'travellers had reached')
        await t.until(() => !t.menu().hidden, 'the menu')
        await t.sleep(900)
        await t.voice.say(0, last, 'zephyr')
        await t.sleep(300)
        const out = { menu: [t.voice.shown(), t.menu().hidden] }
        reader.hideMenu()
        doc.getSelection().removeAllRanges()
        doc.dispatchEvent(new TouchEvent('touchstart', { bubbles: true }))
        await t.voice.say(0, last, 'zephyr')
        await t.sleep(300)
        out.finger = t.voice.shown()
        await t.sleep(900)
        await t.voice.say(0, last, 'zephyr')
        await t.until(t.voice.shown, 'the page to go with the voice again')
        return out
    })
    assert.deepEqual(r, { menu: [false, false], finger: false })
})

test('the voice is found in a chapter so long that the page holds it in parts', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        reader.setOptions({})
        const at = t.at()
        await reader.open({ url: '/book/long.epub' })
        await t.until(() => t.since(at, 'relocate').length, 'the book')
        await t.sleep(900)
        const whole = await t.view().book.sections[0].createDocument()
        const units = [...whole.querySelectorAll('p')].map(p => p.textContent)
        // "Yes." is every fifth line: the 1,500th is in a part not loaded.
        const line = units.length - 500
        const yes = units.findIndex((u, i) => i >= line && u === 'Yes.')
        const found = await t.voice.say(0, yes + 1, 'Yes.')
        await t.until(t.voice.shown, 'the line on the screen')
        const doc = t.contents().find(c => c.overlayer.element.querySelector('g')).doc
        const ps = [...doc.querySelectorAll('p')]
        const mark = doc.defaultView.frameElement
        const onScreen = ps.filter(p => {
            const r = p.getClientRects()[0], f = mark.getBoundingClientRect()
            return r && f.left + r.left >= 0 && f.left + r.left < innerWidth
        }).map(p => ps.indexOf(p))
        // A line the page can't find leaves it where it is.
        const was = reader.textAt().after
        for (const word of [0, 4, 8]) {
            reader.ttsMark(0, 'Not in this chapter.', 9000, '', word, word + 3)
            await t.sleep(400)
        }
        return { found, yes, includes: onScreen.includes(yes), stayed: reader.textAt().after === was,
            moves: t.since(at, 'relocate').slice(-4).map(m => [m.reason, m.sectionFraction]) }
    })
    assert.equal(r.found, false, 'not on the page at first')
    assert.ok(r.includes, `line ${r.yes} is on the screen`)
    assert.ok(r.stayed, JSON.stringify(r.moves))
})

test('a book opens where the voice was, by its words', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    for (const [url, paragraph] of [['/book/test.epub', 12], ['/book/long.epub', 1704]]) {
        const r = await page.evaluate(async (url, paragraph) => {
            await reader.open({ url })
            const whole = await t.view().book.sections[0].createDocument()
            const units = [...whole.querySelectorAll('h1, body > p')].map(p => p.textContent.replace(/\s+/g, ' ').trim())
            const before = units.slice(0, paragraph).map(u => `${u} `).join('')
            // The fraction points elsewhere: the text decides.
            const place = { section: t.view().book.sections[0].id, fraction: 0.3,
                start: before.length, before: before.slice(-100),
                after: units.join(' ').slice(before.length, before.length + 40) }
            const open = async position => {
                const at = t.at()
                await reader.open({ url, position })
                await t.until(() => t.since(at, 'relocate').length, 'the book')
                await t.sleep(300)
                const from = t.since(at, 'relocate').length
                const found = await t.voice.say(0, paragraph, units[paragraph].split(' ')[0])
                await t.sleep(300)
                return { found, shown: t.voice.shown(), moved: t.since(at, 'relocate').length > from,
                    starts: t.since(at, 'opened')[0].starts }
            }
            const { starts, ...there } = await open(place)
            // Words that are gone leave the fraction.
            await reader.open({ url, position: { ...place, after: 'No such words in it' } })
            await t.sleep(300)
            return { there, starts: [starts.length, starts.at(-1)], lost: t.since(0, 'relocate').at(-1).sectionFraction }
        }, url, paragraph)
        assert.deepEqual(r.there, { found: true, shown: true, moved: false }, url)
        assert.equal(r.starts[1].toFixed(6), '1.000000')
        assert.ok(r.lost > 0.2 && r.lost < 0.4, `${url}: ${r.lost}`)
    }
})

test('a page opened elsewhere stays there until asked to go to the voice', async (page, assert) => {
    await page.evaluate(voiceHelpers)
    const r = await page.evaluate(async () => {
        await t.goToSection(1, 0)
        await t.sleep(900)
        const at = t.at()
        const section = () => t.since(0, 'relocate').at(-1).index
        reader.ttsLeave()
        await t.voice.say(0, 1, 'London')
        await t.sleep(400)
        const stayed = section()
        reader.ttsFollow()
        await t.until(() => section() === 0 && t.voice.shown(), 'the voice')
        return { stayed, away: t.since(at, 'ttsAway').map(m => m.away) }
    })
    assert.deepEqual(r, { stayed: 1, away: [true, false] })
})

test('read aloud marks in light and dark themes', async (page, assert) => {
    await page.evaluate(chapterHelpers)
    const text = 'The coaches left London at dawn, and by noon the travellers had reached Bath.'
    const at = text.indexOf('London')
    const r = await page.evaluate(async (text, at) => {
        await t.openChapter(`<h1>Chapter One</h1><p>Before it, a short line.</p><p>${text}</p>
            <p>Nobody on the road spoke of the war, though everyone thought of it, and the
            lanterns by the quay were lit early that evening.</p>`)
        reader.ttsMark(0, text, 0, '', at, at + 6)
        await t.sleep(200)
        return t.live()
    }, text, at)
    assert.deepEqual(r, { 'mg-tts': text, 'mg-tts-word': 'London' })
    await page.shot('read-aloud-light')
    const dark = await page.evaluate(async () => {
        reader.setOptions({ theme: { bg: '#000000', fg: '#e5e5e7', link: '#6ea8ff', dark: true } })
        await t.sleep(300)
        return t.live()
    })
    assert.deepEqual(dark, r, 'the marks stay when the theme changes')
    await page.shot('read-aloud-dark')
})
