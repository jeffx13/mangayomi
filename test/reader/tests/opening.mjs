import { test } from './registry.mjs'

test('the book opens on its first chapter', async (page, assert) => {
    const r = await page.evaluate(() => ({
        opened: __messages.find(m => m.type === 'opened'),
        text: t.doc(0)?.querySelector('#dawn')?.textContent,
    }))
    assert.equal(r.opened.sections, 3)
    assert.match(r.text, /^The coaches left London at dawn/)
})

test('an option that changes nothing lays nothing out again', async (page, assert) => {
    const r = await page.evaluate(() => {
        const renderer = t.view().renderer
        const count = { renders: 0, styles: 0 }
        const render = renderer.render.bind(renderer)
        renderer.render = (...a) => { count.renders++; return render(...a) }
        const setStyles = renderer.setStyles.bind(renderer)
        renderer.setStyles = (...a) => { count.styles++; return setStyles(...a) }
        for (let i = 0; i < 5; i++) reader.setOptions({})
        const same = { ...count }
        reader.setOptions({ fontSize: 120 })
        return { same, font: { ...count } }
    })
    assert.deepEqual(r.same, { renders: 0, styles: 0 })
    assert.equal(r.font.styles, 1)
})

test('a saved place is gone to and said, also when the page is there', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const show = async () => {
            const at = t.at()
            await reader.showPlace({ section: '2', fraction: 0 })
            await t.sleep(400)
            return t.since(at, 'relocate').map(m => [m.index, m.reason])
        }
        return { gone: await show(), there: await show() }
    })
    for (const told of [r.gone, r.there])
        assert.ok(told.some(([index, reason]) => index === 2 && reason === 'refresh'), JSON.stringify(r))
})

test("a place follows its section's id when a new edition moved it", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const told = () => t.until(() => __messages.filter(m => m.type === 'relocate').at(-1), 'a place')
        await reader.showPlace({ cfi: 'epubcfi(/6/2!/4/2/1:0)', index: 0, section: 'c3' })
        await t.sleep(400)
        const place = (await told()).index
        reader.addAnnotation({ id: 'h', kind: 'highlight', cfi: 'epubcfi(/6/6!/4/4,/1:0,/1:4)', sectionId: 'c2' })
        await reader.goToStored('epubcfi(/6/6!/4/4,/1:0,/1:4)', 0, 'h')
        await t.sleep(400)
        return { place, highlight: (await told()).index }
    })
    assert.deepEqual(r, { place: 2, highlight: 1 })
})

test('a place or annotation that no longer resolves still opens the book', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><p>Hi</p></body></html>' : null
        const types = async (position, annotations) => {
            const at = t.at()
            await reader.open({ sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'en',
                position, annotations })
            return t.since(at).map(m => m.type)
        }
        const stale = { id: 'bad', kind: 'highlight', cfi: '/4/2', index: 99 }
        return {
            place: await types({ cfi: '/4/2', index: 99 }, []),
            annotation: await types({ cfi: '/4/2/1:3', index: 0 }, [stale]),
        }
    })
    for (const m of [r.place, r.annotation]) {
        assert.ok(m.includes('opened'), m.join())
        assert.ok(!m.includes('failed'), m.join())
    }
})

test('time left in the chapter runs to the next contents item, not the file', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/merged.epub' })
        await t.until(() => t.since(at, 'opened')[0], 'the book')
        const here = await t.until(() => t.since(at, 'relocate').at(-1), 'the page')
        const sections = t.view().getSectionFractions()
        const want = here.time.total * (sections[2] - here.fraction) / (1 - here.fraction)
        return { chapter: here.time.section, want, ofSection: here.time.total * (sections[1] - here.fraction) / (1 - here.fraction) }
    })
    assert.ok(Math.abs(r.chapter - r.want) < 1e-6, `${r.chapter} is not ${r.want}`)
    assert.ok(r.chapter > r.ofSection, 'longer than the file')
})

test("a page says where it starts, to compare with the contents' marks", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const arrive = async (index, go) => {
            const at = t.at()
            await go()
            await t.until(() => t.since(at, 'relocate').some(m => m.index === index), 'the page')
            await t.sleep(150)
            return t.since(at, 'relocate').filter(m => m.index === index).at(-1)
        }
        const out = {}
        const ticks = t.since(0, 'opened')[0].ticks.map(x => x.f)
        out.ticks = ticks
        out.last = await arrive(0, () => t.goToSection('c1', 1))
        out.first = await arrive(1, () => t.goToSection('c2'))

        const chapter = `<!DOCTYPE html><html><body>${`<p>${'word '.repeat(60)}</p>`.repeat(300)}</body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        const at = t.at()
        await reader.open({
            sections: Array.from({ length: 3000 }, (_, i) => ({ title: `Chapter ${i}` })),
            title: 'Web', language: 'en', position: { section: '1500', fraction: 0.73 },
        })
        const opened = await t.until(() => t.since(at, 'opened')[0], 'the web novel')
        const here = await t.until(() => t.since(at, 'relocate').find(m => m.index === 1500), 'the page')
        out.web = { here, from: opened.ticks[1500].f, to: opened.ticks[1501].f }

        const fixedAt = t.at()
        await reader.open({ url: '/book/fixed.epub' })
        const fixed = await t.until(() => t.since(fixedAt, 'opened')[0], 'the fixed book')
        out.fixed = await arrive(1, () => t.goToSection('c2'))
        out.fixedTick = fixed.ticks[1].f
        return out
    })
    const near = (a, b) => assert.ok(Math.abs(a - b) < 1e-12, `${a} is not ${b}`)
    near(r.first.start, r.ticks[1])
    assert.ok(r.last.start < r.ticks[1] && r.last.start >= r.ticks[0], `${r.last.start} on the last page of One`)
    assert.ok(r.last.fraction - r.last.start > 0 && r.last.fraction - r.last.start < 0.3)
    assert.ok(r.last.fraction <= r.ticks[1] + 1e-9)
    const { here, from, to } = r.web
    assert.ok(here.sectionFraction > 0.3, `on page at ${here.sectionFraction}`)
    assert.ok(here.start >= from - 1e-12, `${here.start} is before its chapter's mark ${from}`)
    assert.ok(here.start < to)
    near(here.start, from + here.sectionFraction * (to - from))
    near(r.fixed.start, r.fixedTick)
})

test('contents items in one file are placed by where they are in it', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        await reader.open({ url: '/book/anchors.epub' })
        const opened = await t.until(() => t.since(at, 'opened')[0], 'the book')
        const ticksAt = await t.until(() => __messages.findIndex((m, i) => i >= at && m.type === 'ticks') + 1, 'the places')
        const placed = t.since(at, 'ticks')[0]
        const again = await t.until(() => t.since(ticksAt, 'relocate')[0], 'the page again')
        await t.sleep(200)
        const doc = t.doc(0) ?? await t.until(() => t.doc(0), 'the chapter')
        const text = el => {
            const range = doc.createRange()
            range.setStart(doc.body, 0)
            range.setEndBefore(el)
            return range.toString().length
        }
        const total = doc.body.textContent.length
        const share = id => text(doc.getElementById(id)) / total
        const goAt = t.at()
        await reader.goTo('c1.xhtml#b')
        const two = await t.until(() => t.since(goAt, 'relocate').at(-1)?.toc?.label === 'Two'
            && t.since(goAt, 'relocate').at(-1), 'chapter Two')
        const renderer = t.view().renderer
        return {
            opened: opened.ticks, placed: placed.ticks, count: t.since(at, 'ticks').length, again,
            shares: { b: share('b'), c: share('c') }, two,
            pages: renderer.pages, page: renderer.page,
        }
    })
    assert.ok(r.opened.every(x => x.f < 1e-9), 'all at the file start')
    assert.equal(r.count, 1)
    assert.deepEqual(r.placed.map(x => x.label), ['One', 'Two', 'Three'])
    assert.deepEqual(r.placed.map(x => x.depth), [0, 0, 1])
    assert.deepEqual(r.placed.map(x => x.href.split('#')[1]), ['a', 'b', 'c'])
    const [one, two, three] = r.placed.map(x => x.f)
    assert.ok(Math.abs(one) < 1e-9)
    assert.ok(Math.abs(two - r.shares.b) < 0.01, `${two} is not ${r.shares.b}`)
    assert.ok(Math.abs(three - r.shares.c) < 0.01, `${three} is not ${r.shares.c}`)
    // Told again what is left, as no turn of the page.
    assert.equal(r.again.reason, 'refresh')
    assert.ok(r.again.time.section < r.again.time.total - 1e-6, 'the time left runs to the end of the file')
    // Chapter Two's time and pages run to Three, not to the end of the file.
    const { time, fraction, pagesLeft } = r.two
    const want = time.total * (three - fraction) / (1 - fraction)
    assert.ok(Math.abs(time.section - want) < 1e-6, `${time.section} min, not ${want}`)
    assert.ok(time.section < time.total)
    assert.equal(pagesLeft, Math.max(0, Math.round(three * r.pages) - r.page - 1))
})

test('a web novel and a book open with every option changed', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body><p>Chapter ${m.index}.</p></body></html>` : null
        const options = {
            font: 'Georgia, serif', fontSize: 130, lineHeight: 1.8, margin: 12, maxWidth: 0,
            justify: false, hyphenate: false, letterSpacing: 0.02, wordSpacing: 0.05,
            paragraphs: 'indent', bold: true, publisherStyles: false, view: 'scrolled',
            continuous: false, pageTurn: 'curl', nativeCurl: true, reducedMotion: true,
            taps: 'forward', spread: 'off', horizontal: true, lineGuide: true,
            instantLookup: false, highlightColor: 'blue', highlightUnderline: true,
            insets: { top: 59, bottom: 34, left: 8, right: 8 }, labels: { copy: 'Copier' },
        }
        const said = async (book, theme) => {
            const at = t.at()
            await reader.open({ ...book, options: { ...options, theme } })
            return t.since(at).filter(m => /opened|failed|error/.test(m.type)).map(m => m.message ?? m.type)
        }
        const web = { sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'en' }
        return {
            night: await said(web, { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true }),
            paper: await said({ url: '/book/test.epub' }, { bg: '#f8f1e3', fg: '#4f321c', link: '#8a5a2b', dark: false }),
        }
    })
    assert.deepEqual(r, { night: ['opened'], paper: ['opened'] })
})

test('a page busy for seconds is reported as a stall', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const at = t.at()
        const start = performance.now()
        while (performance.now() - start < 2600) { /* busy */ }
        return t.until(() => t.since(at, 'stall')[0], 'the stall report')
    })
    assert.ok(r.ms >= 2000, `${r.ms} ms`)
})

test('a word gone to is marked until the page is turned or tapped', async (page, assert) => {
    for (const view of ['paginated', 'scrolled']) {
        const r = await page.evaluate(async view => {
            const url = new URLSearchParams(location.search).get('book')
            const cfi = t.view().getCFI(0, t.select(t.doc(0), 'coaches'))
            t.doc(0).getSelection().removeAllRanges()
            const marks = () => t.contents().find(c => c.index === 0)?.overlayer.element.querySelectorAll(':scope > g').length
            const go = async () => {
                await reader.open({ url, position: { cfi, index: 0, mark: true }, options: { view } })
                await t.until(() => marks() === 1, 'the mark')
                // It has to outlast what the page still reports after opening.
                await t.sleep(300)
                return marks()
            }
            const gone = await go()
            reader.next()
            await t.until(() => marks() === 0, 'the mark to go as the page turns')
            const turned = marks()
            await go()
            await t.tap(t.doc(0), 200, 300)
            await t.until(() => marks() === 0, 'the mark to go at a tap')
            return { gone, turned, tapped: marks() }
        }, view)
        assert.deepEqual(r, { gone: 1, turned: 0, tapped: 0 }, `${view}: ${JSON.stringify(r)}`)
    }
})
