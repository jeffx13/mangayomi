const defaults = {
    theme: { bg: '#ffffff', fg: '#1c1c1e', link: '#1a64c8', dark: false },
    font: 'original', // or a CSS font-family list
    fontZh: 'original', // a Chinese book's instead: or heiti | song | kai
    fontSize: 100, // percent of the book's size
    lineHeight: 0, // 0: the book's
    margin: 6, // percent, each side
    maxWidth: 680, // px of one column of text; 0: none
    justify: true,
    hyphenate: true,
    letterSpacing: 0, // em
    wordSpacing: 0, // em
    paragraphs: 'book', // book | indent | spaced
    bold: false,
    publisherStyles: true,
    view: 'paged', // paged | scrolled
    continuous: true, // scrolled: straight across chapter ends
    pageTurn: 'slide', // slide | curl | fade | none
    nativeCurl: false, // the app draws the curl (iOS, Android): see appCurl
    reducedMotion: false, // slide and curl turn at once
    taps: 'margins', // margins | forward | none
    // { lang, by, ahead }: a translation under each paragraph; see Translations.
    translate: null,
    gloss: 0, // meanings above English words rarer than this many; see gloss.js
    // Against stray touches: taps only turn from the edges or ask for the padlock.
    locked: false,
    spread: 'auto', // auto | off
    horizontal: false, // vertical books laid out horizontally
    vertical: false, // Chinese and Japanese books written down the page
    lineGuide: false,
    instantLookup: true, // a long-pressed word opens its card at once
    lookupEdge: 'auto', // where the app puts the card: auto | top | bottom
    highlightColor: 'yellow',
    highlightUnderline: false,
    insets: { top: 44, bottom: 40, left: 0, right: 0 },
    labels: {
        copy: 'Copy', lookup: 'Look up', translate: 'Translate', ask: 'Ask AI',
        highlight: 'Highlight', note: 'Note', delete: 'Delete',
        goToNote: 'Go to note', close: 'Close', retry: 'Retry',
        slow: 'This chapter is taking too long to load.',
    },
}
export let options = structuredClone(defaults)

/** Only for pages that reflow, on iOS and Android (book_curl.dart). */
export const appCurl = () => options.nativeCurl && options.pageTurn === 'curl'
    && options.view !== 'scrolled' && !view?.isFixedLayout

export let view

export let kind = 'book' // or 'web'

export const setKind = value => { kind = value }
export const setView = value => { view = value }
export const useOptions = value => { options = value }
