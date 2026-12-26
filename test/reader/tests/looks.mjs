import { test } from './registry.mjs'

test('scrolled, the text runs between the header and footer and fades at both ends', async (page, assert) => {
    const r = await page.evaluate(async () => {
        reader.setOptions({ view: 'scrolled', maxWidth: 200 })
        const renderer = t.view().renderer
        const box = renderer.shadowRoot.getElementById('container')
        await t.until(() => renderer.scrolled && t.doc(0) && box.scrollHeight > box.clientHeight * 2,
            'the scrolled layout')
        const rect = box.getBoundingClientRect()
        const frame = t.doc(0).defaultView.frameElement.getBoundingClientRect()
        const first = t.doc(0).body.firstElementChild.getBoundingClientRect().top + frame.top
        const before = box.scrollTop
        await t.view().next()
        let last = NaN
        await t.until(async () => {
            const now = box.scrollTop
            const settled = now === last && now !== before
            last = now
            await t.sleep(40)
            return settled
        }, 'the next page')
        const style = getComputedStyle(box)
        return {
            top: rect.top, bottom: innerHeight - rect.bottom, height: rect.height,
            mask: style.maskImage || style.webkitMaskImage, first, moved: box.scrollTop - before,
        }
    })
    await page.shot('scrolled')
    // The default insets: the chapter's name above, the progress line below.
    assert.equal(r.top, 44)
    assert.equal(r.bottom, 40)
    assert.match(r.mask, /linear-gradient/)
    assert.ok(r.first >= 44 + 14, `the chapter's first line, at ${r.first}, is past the fade`)
    assert.ok(Math.abs(r.moved - (r.height - 28)) <= 2,
        `a page moves the text that shows whole: moved ${r.moved} of ${r.height}`)
})

test("a book's dark box keeps readable text in a light theme", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><body><p id="plain">Plain.</p>
            <div style="background:#222;color:#eee"><p id="boxed">Boxed <a href="http://x.test/">link</a>.</p></div>
            <p id="ribbon" style="background-image:url(data:,ribbon);color:#fff">White on a picture.</p>
            <p id="paper" style="background-image:url(data:,paper)">Dark on a picture.</p>
            </body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const doc = await t.until(() => t.doc(0)?.getElementById('boxed') && t.doc(0), 'the chapter')
        const style = id => doc.defaultView.getComputedStyle(doc.querySelector(id))
        const color = id => style(id).color
        const light = { plain: color('#plain'), boxed: color('#boxed'), link: color('#boxed a'), ribbon: color('#ribbon'), paper: color('#paper') }
        reader.setOptions({ theme: { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true } })
        const dark = { ribbon: style('#ribbon').backgroundImage, paper: style('#paper').backgroundImage, text: color('#paper') }
        return { ...light, dark }
    })
    assert.equal(r.plain, 'rgb(28, 28, 30)')
    assert.equal(r.boxed, 'rgb(242, 242, 242)')
    assert.equal(r.link, 'rgb(138, 180, 255)')
    assert.equal(r.ribbon, 'rgb(242, 242, 242)', "a picture's light text stays light")
    assert.equal(r.paper, 'rgb(28, 28, 30)')
    assert.deepEqual(r.dark, { ribbon: 'url("data:,ribbon")', paper: 'none', text: 'rgb(208, 208, 208)' },
        'and a picture for dark text goes in a dark theme')
})

test('a Chinese book takes the font for Chinese books, another the other', async (page, assert) => {
    const r = await page.evaluate(async () => {
        globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><p>字</p></body></html>' : null
        const fonts = async (title, language, fontZh) => {
            const at = t.at()
            await reader.open({ sections: [{ title: 'One' }], title, language, options: { font: 'Georgia', fontZh } })
            const { chinese } = await t.until(() => t.since(at, 'opened')[0], 'the book')
            const doc = await t.until(() => t.doc(0)?.querySelector('p') && t.doc(0), 'the chapter')
            return { chinese, family: getComputedStyle(doc.querySelector('p')).fontFamily,
                names: [...doc.fonts].some(f => /楷体_GB2312/.test(f.family)) }
        }
        return [await fonts('明朝那些事', 'en', 'song'), await fonts('明朝那些事', 'zh', 'original'),
            await fonts('君の名は', 'und', 'song'), await fonts('Emma', 'en', 'song')]
    })
    assert.match(r[0].family, /^"?mg-song/, 'a Chinese book that says English')
    assert.doesNotMatch(r[1].family, /mg-|^Georgia$/, 'its own')
    assert.deepEqual(r.map(x => x.chinese), [true, true, false, false])
    assert.deepEqual(r.map(x => x.names), [true, true, false, false], 'the names Chinese books ask for')
    assert.deepEqual(r.slice(2).map(x => x.family), ['Georgia', 'Georgia'])
})

test('what is drawn black on white goes with the theme, pictures stay', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const drawn = (ink, ground, lines = 5) => {
            const c = Object.assign(document.createElement('canvas'), { width: 44, height: 51 })
            const g = c.getContext('2d')
            if (ground) Object.assign(g, { fillStyle: ground }).fillRect(0, 0, 44, 51)
            g.fillStyle = ink
            for (let n = 0; n < lines; n++) g.fillRect(6, 6 + n * 10, 32, 4)
            return `src="${c.toDataURL()}"`
        }
        const chapter = `<!DOCTYPE html><html><body>
            <p>字<img id="glyph" style="height:1em" ${drawn('#000', '#fff')}>字<img id="clear" style="height:1em" ${drawn('#000')}></p>
            <p>注<img id="icon" style="height:1em" ${drawn('#06c', '#fff')}></p>
            <p>图<img id="diagram" style="height:9em" ${drawn('#000', '#fff', 2)}></p>
            <p>图<img id="photo" style="height:9em" ${drawn('#000', '#999', 2)}></p>
            <p>图<img id="chart" style="height:9em" ${drawn('#c00', '#fff', 2)}></p></body></html>`
        const cover = `<!DOCTYPE html><html><body><div><img id="cover" ${drawn('#000', '#fff', 2)} style="width:80%"></div></body></html>`
        globalThis.__answer = m => m.type === 'section' ? (m.index ? cover : chapter) : null
        await reader.open({ sections: [{ title: 'One' }, { title: 'Two' }], title: 'Web', language: 'zh', options: { view: 'paged' } })
        const doc = await t.until(() => t.doc(0)?.querySelector('#diagram[data-mg-ink]') && t.doc(0), 'the drawing')
        await t.sleep(100)
        const look = el => {
            const { filter, mixBlendMode } = el.ownerDocument.defaultView.getComputedStyle(el)
            return `${filter} ${mixBlendMode}`
        }
        const looks = () => Object.fromEntries([...doc.images].map(i => [i.id, look(i)]))
        const spacing = getComputedStyle(doc.body).textAutospace
        const light = looks()
        reader.setOptions({ theme: { bg: '#000000', fg: '#d0d0d0', link: '#64b5ff', dark: true } })
        const dark = looks()
        await t.view().renderer.goTo({ index: 1, anchor: () => 0 })
        const second = await t.until(() => t.doc(1)?.getElementById('cover'), 'the cover')
        await t.sleep(200)
        const box = second.getBoundingClientRect(), page = second.ownerDocument.documentElement.getBoundingClientRect()
        return { light, dark, spacing, cover: look(second), off: Math.abs((box.top + box.bottom) / 2 - (page.top + page.bottom) / 2) }
    })
    const stays = { icon: 'none normal', photo: 'none normal', chart: 'none normal' }
    assert.deepEqual(r.light, { glyph: 'none multiply', clear: 'none multiply', diagram: 'none multiply', ...stays })
    assert.deepEqual(r.dark, { glyph: 'invert(1) screen', clear: 'invert(1) screen', diagram: 'invert(1) screen', ...stays })
    assert.equal(r.cover, 'none normal', 'a page that is one picture shows it as it is')
    assert.ok(r.off < 8, `and in the middle: ${r.off}px off`)
    assert.equal(r.spacing, 'normal', 'Chinese stands off from numbers')
})

test("turning \"Book's design\" off replaces the book's font, line height and indent", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const doc = t.doc(0)
        const style = doc.createElement('style')
        style.textContent = 'body { font-family: Courier; line-height: 1.1 } p { text-indent: 3em }'
        doc.head.append(style)
        const p = doc.getElementById('dawn')
        const look = () => {
            const s = doc.defaultView.getComputedStyle(p)
            return { font: s.fontFamily, line: s.lineHeight, indent: s.textIndent }
        }
        const book = look()
        reader.setOptions({ publisherStyles: false })
        await t.sleep(100)
        return { book, plain: look() }
    })
    assert.match(r.book.font, /Courier/)
    assert.match(r.plain.font, /Georgia/)
    assert.notEqual(r.plain.line, r.book.line)
    assert.equal(r.plain.indent, '0px')
})

test('indented paragraphs leave centred lines, and in English the first one, alone', async (page, assert) => {
    const r = await page.evaluate(async () => {
        const indents = async language => {
            globalThis.__answer = m => m.type === 'section' ? '<!DOCTYPE html><html><body><h1>One</h1><p>First.</p>'
                + '<p>Second.</p><p style="text-align: center">* * *</p></body></html>' : null
            await reader.open({ sections: [{ title: 'One' }], title: 'Web', language, options: { paragraphs: 'indent' } })
            const { doc } = await t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild), 'the chapter')
            return [...doc.querySelectorAll('p')].map(p => {
                const style = doc.defaultView.getComputedStyle(p)
                return parseFloat(style.textIndent) / parseFloat(style.fontSize)
            })
        }
        return { en: await indents('en'), zh: await indents('zh') }
    })
    assert.deepEqual(r, { en: [0, 1.4, 0], zh: [2, 2, 0] })
})

test("wide code and tables of a book stay inside the page", async (page, assert) => {
    const r = await page.evaluate(async () => {
        const chapter = `<!DOCTYPE html><html><head><style>pre { white-space: pre } td { white-space: nowrap }</style></head>
            <body><p id="plain">${'Plain words. '.repeat(20)}</p>
            <pre id="code">${'const answer = fortyTwo(); '.repeat(8)}</pre>
            <table id="table"><tr>${'<td>Unhyphenatable</td>'.repeat(8)}</tr></table></body></html>`
        globalThis.__answer = m => m.type === 'section' ? chapter : null
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const doc = await t.until(() => t.doc(0)?.getElementById('table') && t.doc(0), 'the chapter')
        const width = id => doc.getElementById(id).getBoundingClientRect().width
        const code = doc.getElementById('code')
        return { page: width('plain'), table: width('table'), over: code.scrollWidth - code.clientWidth }
    })
    await page.shot('wide')
    assert.ok(r.table <= r.page + 1, `the table is ${r.table} wide in a column of ${r.page}`)
    assert.ok(r.over <= 1, `code runs ${r.over} past its box`)
})
