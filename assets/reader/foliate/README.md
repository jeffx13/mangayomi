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
  bare module name only a bundler resolves; every engine the app runs on has
  constructable stylesheets;
- `paginator.js`'s `#turnPage` releases its navigation lock in a `finally`,
  so a turn that throws cannot leave page turns ignored for good;
- `view.js`'s `search` takes a `signal`: once it is aborted the search
  draws nothing more, which it would for the section it was reading;
- `paginator.js`: a turn to a section being loaded beside the page waits for
  that section only, not for every one ahead, goes to it rather than past
  the last one loaded, and can be called off by turning back or jumping; two
  loads of one section are one.

To update: copy the same files from a newer commit, make the same changes,
and record the commit above.
