import { viewable } from './pictures.js'
import { post, report } from './app.js'
import { outerRect, pagePoint, toBase64 } from './dom.js'
import { hideMenu } from './menu.js'
import { options } from './state.js'

const sourceOf = img => img.currentSrc || img.src || img.getAttribute?.('href')
    || img.getAttributeNS?.('http://www.w3.org/1999/xlink', 'href')

export const zoomImage = async (img, at, ready) => {
    try {
        const src = sourceOf(img)
        if (!src) return
        // The page can only fetch from its own origin; the app downloads web images.
        const elsewhere = /^https?:/i.test(src) && new URL(src).origin !== location.origin
        const blob = elsewhere ? null : await (await fetch(src)).blob()
        const picture = blob ? { data: await toBase64(await viewable(blob)) } : { url: src }
        await ready
        await post('image', { ...picture, at })
    } catch (e) {
        report('image', e)
    }
}

/** [box] is the copy unscaled; [from] is where the fingers took hold. */
export let pinch = null

const twoFingers = (e, doc) => {
    const [a, b] = [...e.touches].map(touch => pagePoint(doc, touch))
    return {
        x: (a.x + b.x) / 2, y: (a.y + b.y) / 2,
        apart: Math.max(1, Math.hypot(a.x - b.x, a.y - b.y)),
    }
}

export const onPinchStart = (e, doc) => {
    if (pinch || e.touches.length !== 2) return
    const [a, b] = e.touches
    const between = doc.elementFromPoint((a.clientX + b.clientX) / 2, (a.clientY + b.clientY) / 2)
    const img = [a.target, b.target, between]
        .map(node => node?.closest?.('img, image')).find(found => found && sourceOf(found))
    if (!img) return
    hideMenu()
    post('pinch', { on: true })
    const { left, right, top, bottom } = outerRect(doc, img.getBoundingClientRect())
    const layer = document.createElement('div')
    layer.id = 'picture'
    const copy = new Image()
    copy.src = sourceOf(img)
    layer.append(copy)
    document.body.append(layer)
    const p = pinch = {
        img, layer, copy, from: twoFingers(e, doc),
        box: { left, top, width: right - left, height: bottom - top },
    }
    hold(p, 1, left, top)
    copy.decode().then(() => {
        if (layer.isConnected) img.style.visibility = 'hidden'
    }, () => {})
}

const hold = (p, scale, left, top) => {
    Object.assign(p, { scale, left, top })
    const { box, copy, layer } = p
    for (const side in box) copy.style[side] = `${box[side]}px`
    copy.style.transform = `translate(${left - box.left}px, ${top - box.top}px) scale(${scale})`
    layer.style.setProperty('--shade', Math.min(1, Math.max(0, (scale - 1) * 2)))
}

export const onPinchMove = (e, doc) => {
    if (!pinch) return
    if (e.cancelable) e.preventDefault()
    e.stopImmediatePropagation()
    if (pinch.ended || e.touches.length !== 2) return
    const { box, from } = pinch
    const now = twoFingers(e, doc)
    const scale = Math.max(0.7, now.apart / from.apart)
    // The spot taken hold of stays between the fingers.
    hold(pinch, scale, now.x - (from.x - box.left) * scale, now.y - (from.y - box.top) * scale)
}

export const onPinchEnd = e => {
    if (!pinch) return
    if (!pinch.ended) {
        pinch.ended = true
        void letGo(pinch)
    }
    // A finger still down moves nothing.
    if (!e.touches.length) pinch = null
}

const letGo = async p => {
    const { img, layer, copy, box } = p
    const remove = () => {
        if (!layer.isConnected) return
        layer.remove()
        img.style.visibility = ''
        post('pinch', { on: false })
    }
    layer.onclick = remove
    layer.classList.add('settle')
    const settled = new Promise(r => setTimeout(r, 200))
    const { naturalWidth: w, naturalHeight: h } = copy
    // Locked, the picture goes back: the viewer stays shut.
    if (!w || p.scale < 1.1 || options.locked) {
        hold(p, 1, box.left, box.top)
        return settled.then(remove)
    }
    // As the viewer has it: the whole picture at least, no gap along an edge.
    const onPage = Math.min(box.width / w, box.height / h)
    const across = innerWidth / w, down = innerHeight / h
    const scale = Math.min(Math.max(onPage * p.scale, Math.min(across, down)), Math.max(across, down) * 4)
    const middle = (at, size, shown, room) => {
        const spare = (shown - room) / 2
        return spare <= 0 ? room / 2 : Math.min(room / 2 + spare, Math.max(room / 2 - spare, at + size / 2))
    }
    const x = middle(p.left, box.width * p.scale, w * scale, innerWidth)
    const y = middle(p.top, box.height * p.scale, h * scale, innerHeight)
    const grown = scale / onPage
    hold(p, grown, x - box.width * grown / 2, y - box.height * grown / 2)
    layer.style.setProperty('--shade', 1)
    await zoomImage(img, { scale, x, y }, settled)
    // Once the viewer covers it.
    setTimeout(remove, 300)
}
