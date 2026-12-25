import { guide } from './dom.js'
import { options } from './state.js'
import { changed } from './turns.js'

export const applyGuide = () => {
    guide.hidden = !options.lineGuide
    const px = 16 * options.fontSize / 100 * (options.lineHeight || 1.55)
    guide.style.setProperty('--h', `${Math.round(px * 2.1)}px`)
}

// Only the grip takes touches: the words under the band stay selectable.
{
    const band = guide.querySelector('.band')
    const grip = guide.querySelector('.grip')
    let start = null
    const moveTo = top => {
        const min = options.insets.top
        const max = innerHeight - options.insets.bottom - band.offsetHeight
        guide.style.setProperty('--y', `${Math.min(Math.max(min, top), Math.max(min, max))}px`)
    }
    grip.addEventListener('pointerdown', e => {
        start = { y: e.clientY, top: band.getBoundingClientRect().top }
        grip.setPointerCapture(e.pointerId)
    })
    grip.addEventListener('pointermove', e => {
        if (start) moveTo(start.top + e.clientY - start.y)
    })
    const drop = () => {
        start = null
        // It lies over every page.
        changed('page')
    }
    grip.addEventListener('pointerup', drop)
    grip.addEventListener('pointercancel', drop)
    // A turned phone keeps the band on the screen.
    addEventListener('resize', () => {
        if (!guide.hidden) moveTo(band.getBoundingClientRect().top)
    })
}
