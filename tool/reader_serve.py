"""Serve the book reader's page with a book, for a browser (the browser pane).

Usage: python -I tool/reader_serve.py --book PATH [--port 8431]

  http://127.0.0.1:PORT/          the reader on the book; messages it would
                                  send the app go to the console and to
                                  window.__messages, `reader.*` drives it
  http://127.0.0.1:PORT/sheet     a contact sheet: the book on a phone-sized
                                  page (390x700) in several themes, fonts
                                  and layouts
  ...?options={json}              the reader with these options (see
                                  `defaults` in assets/reader/reader.js)

Serves assets/reader as the app does (OpenDyslexic from assets/fonts), so a
change there shows on reload. Not the app's server: no token, no Dart.
"""
import argparse
import json
import mimetypes
import pathlib
import sys
import urllib.parse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ROOT = pathlib.Path(__file__).resolve().parent.parent
READER = ROOT / 'assets' / 'reader'
DYSLEXIC = ROOT / 'assets' / 'fonts' / 'OpenDyslexic'
TYPES = {'.js': 'text/javascript', '.mjs': 'text/javascript', '.woff2': 'font/woff2',
         '.otf': 'font/otf', '.epub': 'application/epub+zip', '.css': 'text/css',
         '.html': 'text/html; charset=utf-8', '.fb2': 'application/x-fictionbook+xml'}

VARIANTS = [
    ('White, pages', {}),
    ('Paper, Literata', {'theme': {'bg': '#f8f1e3', 'fg': '#4f321c', 'link': '#8a5a2b'},
                         'font': '"Literata", serif'}),
    ('Night, scroll', {'theme': {'bg': '#000000', 'fg': '#d0d0d0', 'link': '#64b5ff', 'dark': True},
                       'view': 'scrolled'}),
    ('Quiet, large, spaced', {'theme': {'bg': '#4a4a4d', 'fg': '#e8e8e8', 'link': '#9ccaff', 'dark': True},
                              'fontSize': 130, 'paragraphs': 'spaced', 'justify': False}),
    ('Calm, Atkinson, bold', {'theme': {'bg': '#f1e5c9', 'fg': '#3b3026', 'link': '#7a4e1d'},
                              'font': '"Atkinson Hyperlegible", sans-serif', 'bold': True}),
    ('Focus, two pages', {'theme': {'bg': '#fffcf0', 'fg': '#262626', 'link': '#2b5d9e'},
                          'spread': 'auto', 'maxWidth': 420}),
]


def sheet(book):
    cells = ''.join(
        f'<figure><figcaption>{label}</figcaption><iframe src="/reader/index.html?'
        f'{urllib.parse.urlencode({"book": book, "options": json.dumps(opts)})}"></iframe></figure>'
        for label, opts in VARIANTS)
    return f'''<!DOCTYPE html><meta charset="utf-8"><title>Reader sheet</title>
<style>body{{margin:8px;font:13px system-ui;background:#ddd}}
main{{display:flex;flex-wrap:wrap;gap:8px}}
figure{{margin:0;width:236px;height:446px;overflow:hidden}}figcaption{{padding:2px 0}}
iframe{{width:390px;height:700px;border:1px solid #999;background:#fff;
transform:scale(.6);transform-origin:0 0}}</style>
<main>{cells}</main>'''


def main(argv):
    ap = argparse.ArgumentParser(description=(__doc__ or '').split('\n')[0])
    ap.add_argument('--book', required=True, type=pathlib.Path)
    ap.add_argument('--port', type=int, default=8431)
    args = ap.parse_args(argv)
    book = args.book.resolve()
    if not book.is_file():
        ap.error(f'no book at {book}')
    book_url = '/book/' + urllib.parse.quote(book.name)

    class Handler(SimpleHTTPRequestHandler):
        def log_request(self, code='-', size='-'):
            if str(code).isdigit() and int(code) >= 400:  # quiet when all is well
                super().log_request(code, size)

        def send_file(self, path, csp=None):
            if not path.is_file():
                self.send_error(404)
                return
            data = path.read_bytes()
            self.send_response(200)
            self.send_header('Content-Type', TYPES.get(path.suffix, mimetypes.guess_type(path.name)[0] or 'application/octet-stream'))
            self.send_header('Content-Length', str(len(data)))
            self.send_header('Cache-Control', 'no-store')
            if csp:
                self.send_header('Content-Security-Policy', csp)
            self.end_headers()
            self.wfile.write(data)

        def do_GET(self):
            url = urllib.parse.urlparse(self.path)
            path = urllib.parse.unquote(url.path)
            if path == '/':
                self.send_response(302)
                self.send_header('Location', '/reader/index.html?' + urllib.parse.urlencode({'book': book_url}))
                self.end_headers()
            elif path == '/sheet':
                data = sheet(book_url).encode()
                self.send_response(200)
                self.send_header('Content-Type', 'text/html; charset=utf-8')
                self.end_headers()
                self.wfile.write(data)
            elif path.startswith('/book/'):
                self.send_file(book)
            elif path.startswith('/reader/fonts/OpenDyslexic-'):
                self.send_file(DYSLEXIC / path.rsplit('/', 1)[1])
            elif path.startswith('/reader/'):
                target = (READER / path[len('/reader/'):]).resolve()
                if READER not in target.parents:
                    self.send_error(403)
                    return
                # as BookServer: a book file's page shows only its own pictures
                book_page = target.name == 'index.html' and 'book' in urllib.parse.parse_qs(url.query)
                self.send_file(target, "img-src 'self' blob: data:; media-src 'self' blob: data:" if book_page else None)
            else:
                self.send_error(404)

    server = ThreadingHTTPServer(('127.0.0.1', args.port), Handler)
    print(f'http://127.0.0.1:{args.port}/  and  /sheet  ({book.name})', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
