"""Builds the lists that say how common a word is (assets/words).

English from ECDICT (github.com/skywind3000/ECDICT, MIT), whose "frq" ranks
words by the Corpus of Contemporary American English; Chinese from jieba's
dictionary (github.com/fxsjy/jieba, MIT), which counts each word. A line of the
output is one rank, the commonest first: an English word with its inflected
forms, tab between them, or a Chinese word.

    python -I tool/word_ranks.py ecdict.csv jieba.txt assets/words
"""

import csv
import gzip
import re
import sys
from pathlib import Path

COUNT = 20000
WORD = re.compile(r"^[A-Za-z][A-Za-z'\-]*$")
HAN = re.compile(r"^[㐀-鿿]+$")


def english(path: Path) -> list[str]:
    csv.field_size_limit(10**8)
    ranked, forms, base = [], {}, {}
    with path.open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            word = row["word"].strip().lower()
            if not WORD.match(word):
                continue
            exchange = dict(p.split(":", 1) for p in row["exchange"].split("/") if ":" in p)
            if exchange.get("0", "").lower() not in ("", word):
                base[word] = exchange["0"].lower()
            for code, form in exchange.items():
                if len(code) == 1 and code in "pdi3srt":
                    forms.setdefault(word, set()).update(
                        one.strip().lower() for one in form.split(",") if WORD.match(one.strip())
                    )
            rank = int(row["frq"] or 0)
            if rank:
                ranked.append((rank, word))
    lines, seen = [], set()
    for _, word in sorted(ranked):
        # A form stands with its word, unless it came first by itself.
        if word in seen or base.get(word) in seen:
            continue
        line = [word, *sorted(forms.get(word, set()) - seen - {word})]
        seen.update(line)
        lines.append("\t".join(line))
        if len(lines) == COUNT:
            break
    return lines


def chinese(path: Path) -> list[str]:
    counted = []
    for line in path.read_text("utf-8").splitlines():
        word, count, *_ = line.split(" ")
        if HAN.match(word):
            counted.append((-int(count), word))
    return [word for _, word in sorted(counted)[:COUNT]]


def main() -> None:
    ecdict, jieba, out = map(Path, sys.argv[1:])
    out.mkdir(parents=True, exist_ok=True)
    for name, lines in (("en", english(ecdict)), ("zh", chinese(jieba))):
        packed = gzip.compress("\n".join(lines).encode(), 9, mtime=0)
        (out / f"{name}.txt.gz").write_bytes(packed)
        print(f"{name}: {len(lines)} ranks, {len(packed) / 1024:.0f} KB; {lines[:3]} ... {lines[-3:]}")


if __name__ == "__main__":
    main()
