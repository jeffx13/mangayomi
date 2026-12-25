// As the app's extractor sees it (section_text.dart), to find words in it.
const GAP_TAGS = new Set(['p', 'div', 'li', 'ul', 'ol', 'dl', 'dd', 'dt', 'blockquote', 'pre', 'br', 'hr',
    'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'table', 'tr', 'td', 'th', 'caption', 'section', 'article', 'aside',
    'nav', 'header', 'footer', 'main', 'figure', 'figcaption', 'address', 'details', 'summary', 'body'])

const SKIPPED_TAGS = new Set(['script', 'style', 'template', 'noscript'])
const UNSPOKEN_TAGS = new Set(['rt', 'rp', 'figcaption', 'figure', 'aside'])
const UNSPOKEN_TYPES = new Set(['noteref', 'backlink', 'pagebreak', 'footnote', 'footnotes', 'endnote',
    'endnotes', 'rearnote', 'sidebar'])
const UNSPOKEN_ROLES = new Set(['doc-noteref', 'doc-backlink', 'doc-pagebreak', 'doc-footnote',
    'doc-endnote', 'doc-endnotes'])
const OPS = 'http://www.idpf.org/2007/ops'

/** The app applies the same list (section_text.dart). */
const unspoken = el => UNSPOKEN_TAGS.has(el.localName)
    || (el.getAttribute('epub:type') ?? el.getAttributeNS(OPS, 'type') ?? '')
        .split(/\s+/).some(w => UNSPOKEN_TYPES.has(w))
    || UNSPOKEN_ROLES.has(el.getAttribute('role'))
    || (el.localName === 'sup' && !!el.querySelector('a'))

const SPACE = /\s/
export let textIndexBuilds = 0
export const textIndexes = new WeakMap()

/** Character i of the text came from nodes[nodeOf[i]] at offset offOf[i]. */
export const textIndexOf = doc => {
    let index = textIndexes.get(doc)
    if (index) return index
    textIndexBuilds++
    const nodes = [], nodeNo = new Map(), nodeOf = [], offOf = []
    let text = '', gap = false, lastNo = 0, lastOff = 0
    const walk = parent => {
        for (const node of parent.childNodes) {
            if (node.nodeType === 3) {
                const data = node.data
                let no = -1
                for (let i = 0; i < data.length; i++) {
                    if (SPACE.test(data[i])) {
                        gap = true
                        continue
                    }
                    if (no < 0) {
                        no = nodes.length
                        nodes.push(node)
                        nodeNo.set(node, no)
                    }
                    if (gap && text) {
                        text += ' '
                        nodeOf.push(lastNo)
                        offOf.push(lastOff)
                    }
                    gap = false
                    text += data[i]
                    nodeOf.push(lastNo = no)
                    offOf.push(lastOff = i)
                }
            } else if (node.nodeType === 1) {
                const name = node.localName
                if (SKIPPED_TAGS.has(name) || node.classList.contains('mg-error') || unspoken(node)) continue
                const block = GAP_TAGS.has(name)
                if (block) gap = true
                walk(node)
                if (block) gap = true
            }
        }
    }
    if (doc.body) walk(doc.body)
    index = { text, nodes, nodeNo, nodeOf, offOf }
    textIndexes.set(doc, index)
    return index
}

export const textOffsetAt = (index, container, offset) => {
    let node = container, off = offset
    if (container.nodeType !== 3) {
        node = container.childNodes[offset]
        if (!node) {
            node = container
            while (node && !node.nextSibling) node = node.parentNode
            node = node?.nextSibling
        }
        off = 0
        const walker = container.ownerDocument.createTreeWalker(container.ownerDocument.body)
        walker.currentNode = node ?? container
        while (node && !index.nodeNo.has(node)) node = walker.nextNode()
    } else if (!index.nodeNo.has(node)) {
        return textOffsetAt(index, node.parentNode, [...node.parentNode.childNodes].indexOf(node) + 1)
    }
    if (!node) return index.text.length
    const no = index.nodeNo.get(node)
    let lo = 0, hi = index.text.length
    while (lo < hi) {
        const mid = (lo + hi) >> 1
        const before = index.nodeOf[mid] < no || (index.nodeOf[mid] === no && index.offOf[mid] < off)
        if (before) lo = mid + 1
        else hi = mid
    }
    return lo
}

export const textRange = (doc, index, from, to) => {
    const range = doc.createRange()
    range.setStart(index.nodes[index.nodeOf[from]], index.offOf[from])
    range.setEnd(index.nodes[index.nodeOf[to - 1]], index.offOf[to - 1] + 1)
    return range
}

export const textFrom = (doc, container, offset) => {
    const found = textIndexOf(doc)
    const { text } = found
    let at = textOffsetAt(found, container, offset)
    while (text[at] === ' ') at++
    return { before: text.slice(Math.max(0, at - 100), at), after: text.slice(at, at + 200) }
}
