# foliate-js (Readest's fork), vendored

The book reader's engine: https://github.com/readest/foliate-js at
c568574301191955df96c2e32ed5b9b5a50ff25e (2026-12-11), MIT (`LICENSE`).

Only the files the reader imports, as they are there: `view.js`,
`paginator.js`, `epub.js`, `epubcfi.js`, `progress.js`, `overlayer.js`,
`search.js`, `text-walker.js`, `footnotes.js`, `section-chunks.js`,
`fixed-layout.js`, `mobi.js`, `fb2.js`, `comic-book.js`, `vendor/zip.js`,
`vendor/fflate.js`. Left out: PDF (`pdf.js` and `vendor/pdfjs`, about 10 MB),
`tts.js` (the app reads aloud itself), the dictionary, OPDS and demo files.

Changed here:

- line endings made LF;
- `fixed-layout.js` no longer imports `construct-style-sheets-polyfill`, a
  bare module name only a bundler resolves; its styles are a `<style>` element,
  since iOS 16.0 to 16.3 have no constructable stylesheets;
- `paginator.js`'s `#turnPage` releases its navigation lock in a `finally`,
  so a turn that throws cannot leave page turns ignored for good;
- `view.js`'s `search` takes a `signal`: once it is aborted the search
  draws nothing more, which it would for the section it was reading;
- `paginator.js`: a turn to a section being loaded beside the page waits for
  that section only, not for every one ahead, goes to it rather than past
  the last one loaded, and can be called off by turning back or jumping; two
  loads of one section are one;
- `paginator.js`, scrolled: the section gone to counts as the one on screen
  until the reader scrolls, and at the end the last one, though neither fills
  half of it; a section shorter than the screen opens at its top; and what is
  scrolled while the sections ahead load is told at once and not undone;
- `overlayer.js`'s `hitTest` gives the smallest mark under the point and
  takes a filter; `view.js` leaves search hits and the voice's marks out;
- `view.js`: the app draws the search hits (`draw-annotation`, with
  `current` for the one `showHit` went to), `redrawSearch` draws them again
  in new colors, and both touch the loaded sections only;
- `view.js`: `draw-annotation` also comes, without a range, for an annotation
  whose place the section no longer has;
- `search.js` and `text-walker.js`: an excerpt has a space where a block or a
  line ends;
- `paginator.js`: a turn says it turned, so the reader counts it as reading:
  a scrolled `next`/`prev` relocates as `scroll`, and one that goes to another
  section as `page`, not as a jump;
- `paginator.js`: a share of a section goes to the screen that holds it, as a
  relocate tells it back, where it was one screen early in the second half;
- `view.js` and `progress.js`: `goToLocation` goes to where a location begins.

To update: copy the same files from a newer commit, make the same changes,
and record the commit above.
