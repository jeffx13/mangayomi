"""Trims a saved web page to the part a parser reads, for a test fixture.

Keeps the stretch of the page from the first match of --start up to the
first match of --end after it (or the end), plus any --keep snippets (a
canonical link, say), wrapped in a bare html document. Scripts, styles,
SVG, comments and runs of spaces go; the HTML parser the app uses closes
whatever the cut leaves open.

  python -I tool/trim_page.py PAGE.html OUT.html --start '<div class="qdef"' --end 'id="sentenceSeg"'
"""

import argparse
import re
import sys
from pathlib import Path


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('page', type=Path)
    ap.add_argument('out', type=Path)
    ap.add_argument('--start', required=True, help='regex where the kept part starts')
    ap.add_argument('--end', help='regex where it stops (not kept)')
    ap.add_argument('--keep', action='append', default=[], help='regex of a snippet kept from elsewhere')
    ap.add_argument('--drop', action='append', default=[], help='regex of a non-nested element to remove')
    a = ap.parse_args()

    s = a.page.read_text(encoding='utf-8')
    s = re.sub(r'<script\b.*?</script>|<style\b.*?</style>|<svg\b.*?</svg>|<noscript\b.*?</noscript>|<!--.*?-->',
               '', s, flags=re.DOTALL | re.IGNORECASE)
    kept = [m.group(0) for k in a.keep for m in [re.search(k, s, re.DOTALL)] if m]
    m = re.search(a.start, s)
    if not m:
        print(f'--start not found: {a.start}', file=sys.stderr)
        return 1
    body = s[m.start():]
    if a.end:
        e = re.search(a.end, body[1:])
        if e:
            body = body[:e.start() + 1]
    for d in a.drop:
        body = re.sub(d, '', body, flags=re.DOTALL)
    body = re.sub(r'>\s+<', '> <', body)
    body = re.sub(r'[ \t\r\n]+', ' ', body)
    out = '<!DOCTYPE html>\n<html><head>' + ''.join(kept) + '</head><body>\n' + body + '\n</body></html>\n'
    a.out.parent.mkdir(parents=True, exist_ok=True)
    a.out.write_bytes(out.encode('utf-8'))
    print(f'{a.out}: {len(out.encode("utf-8")) // 1024} KB from {a.page.stat().st_size // 1024} KB')
    return 0


if __name__ == '__main__':
    sys.exit(main())
