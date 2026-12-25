export const chapterHelpers = () => {
    t.openChapter = async (body, options = {}) => {
        globalThis.__answer = m => m.type === 'section'
            ? `<!DOCTYPE html><html><body>${body}</body></html>` : null
        reader.setOptions(options)
        await reader.open({ sections: [{ title: 'One' }], title: 'Web', language: 'en' })
        const content = await t.until(() => t.contents().find(c => c.index === 0 && c.doc.body.firstChild),
            'the chapter')
        const marks = new Map()
        const { overlayer } = content
        const add = overlayer.add.bind(overlayer)
        const remove = overlayer.remove.bind(overlayer)
        overlayer.add = (key, range, ...rest) => {
            const parent = range.startContainer.parentElement
            marks.set(key, { text: range.toString(), at: parent.closest('[id]')?.id })
            return add(key, range, ...rest)
        }
        overlayer.remove = key => {
            marks.delete(key)
            return remove(key)
        }
        t.live = () => Object.fromEntries([...marks].map(([k, v]) => [k, v.text]))
        t.where = key => marks.get(key)?.at
        t.overlayer = overlayer
        return content.doc
    }
}
