import { options, view } from './state.js'

const $ = s => document.querySelector(s)
export const bookEl = $('#book')
export const menu = $('#menu')
export const note = $('#note')
export const guide = $('#guide')
export const loading = $('#loading')

export const toBase64 = blob => new Promise((resolve, reject) => {
    const r = new FileReader()
    r.onload = () => resolve(String(r.result).split(',')[1] ?? '')
    r.onerror = () => reject(r.error)
    r.readAsDataURL(blob)
})

export const frameOf = doc => doc.defaultView?.frameElement

/** A fixed-layout book's page is drawn scaled. */
export const outerRect = (doc, rect) => {
    const frame = frameOf(doc)
    const { left, top, width } = frame?.getBoundingClientRect() ?? { left: 0, top: 0 }
    const scale = frame?.offsetWidth ? width / frame.offsetWidth : 1
    return {
        left: left + rect.left * scale, right: left + rect.right * scale,
        top: top + rect.top * scale, bottom: top + rect.bottom * scale,
    }
}

export const pagePoint = (doc, { clientX: x, clientY: y }) => {
    const { left, top } = outerRect(doc, { left: x, right: x, top: y, bottom: y })
    return { x: left, y: top }
}

/** A word may be hyphenated across pages, and a fixed-layout book keeps hidden
 * pages ready. */
export const onScreen = (doc, range) => {
    if (!frameOf(doc)?.getClientRects().length
        || !view.renderer.getContents().some(c => c.doc === doc)) return false
    const rects = [...range.getClientRects()].filter(r => r.width || r.height)
    return !rects.length || rects.some(rect => {
        const r = outerRect(doc, rect)
        const x = (r.left + r.right) / 2, y = (r.top + r.bottom) / 2
        return x >= 0 && x < innerWidth && y >= options.insets.top && y < innerHeight - options.insets.bottom
    })
}
