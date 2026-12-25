"""Builds the reader's offline Chinese-English dictionary from CC-CEDICT.

CC-CEDICT (cc-cedict.org, published by MDBG, CC BY-SA 4.0) has a line for each
word: its traditional and simplified form, its pinyin and its senses. The
output is one file in ecdict.py's container, which the app downloads from
Settings and reads with binary search (OfflineDictionary.lookupChinese):

    "ECD1", u32 count, u32 offsets[count + 1], then UTF-8 records sorted by
    key: key \\t pinyin \\t senses \\t pinyin \\t senses ...

A key is a simplified or a traditional word, each pair one of its readings,
its senses parted by "/". The record of a traditional word holds only its
simplified one, unless it stands for several words.

    python -I tool/cedict.py cedict.txt.gz            # stats only
    python -I tool/cedict.py cedict.txt.gz --out FILE # also write (and FILE.gz)
"""

from __future__ import annotations

import argparse
import gzip
import re
import struct
import sys
import unicodedata
from pathlib import Path

LINE = re.compile(r"^(\S+) (\S+) \[([^\]]*)\] /(.*)/\s*$")
HAN = re.compile(r"[㐀-鿿豈-﫿\U00020000-\U0003ffff]")
SYLLABLE = re.compile(r"^([A-Za-z:]+)([1-5])$")
ACCENTS = {"1": "̄", "2": "́", "3": "̌", "4": "̀", "5": ""}
SOUNDS = r"\[([^\]]*[A-Za-z:][1-5][^\]]*)\]"
# Another word a sense names: traditional|simplified[pin1 yin1], either half.
WORD = re.compile(r"(?:[^\s|\[\]/()]+\|)?([^\s|\[\]/()]+)" + SOUNDS)
# A pronunciation outside brackets: "also pr. yi1mo2-yi1yang4".
BARE = re.compile(r"(?<=pr\. )[A-Za-z:]+[1-5](?:[ -]?[A-Za-z:]+[1-5])*")


def syllable(text: str) -> str | None:
    """nu:3 as nǚ; None for what is no syllable (a letter, a comma)."""
    m = SYLLABLE.match(text)
    if not m:
        return None
    letters = m[1].replace("u:", "ü").replace("U:", "Ü")
    low = letters.lower()
    at = next((low.index(v) for v in ("a", "e", "ou") if v in low), -1)
    if at < 0:
        vowels = [i for i, c in enumerate(low) if c in "iouü"]
        at = vowels[-1] if vowels else 0
    marked = letters[: at + 1] + ACCENTS[m[2]] + letters[at + 1 :]
    return unicodedata.normalize("NFC", marked)


def pinyin(text: str) -> str:
    """tou2 kao4 as tóukào, Xi1 an1 as Xī'ān, names apart at their capitals."""
    out = ""
    joins = False
    for part in re.sub(r"([1-5])(?=[A-Za-z])", r"\1 ", text).split():
        sound = syllable(part)
        if sound is None:
            out += part if part in {",", "·", ":"} else f" {part}" if out else part
            joins = part == "·"
            if part == ",":
                out += " "
                joins = True
            continue
        apart = not joins or (sound[0].isupper() and not out.endswith((" ", "·")))
        if out and apart:
            out += " "
        elif out and out[-1].isalpha() and sound[0].lower() in "aāáǎàeēéěèoōóǒò":
            out += "'"
        out += sound
        joins = True
    return out


def clean(sense: str) -> str:
    """A sense for a reader of simplified Chinese; empty for a measure word."""
    if sense.startswith("CL:"):
        return ""
    sense = WORD.sub(lambda m: f"{m[1]} ({pinyin(m[2])})", sense)
    sense = re.sub(SOUNDS, lambda m: pinyin(m[1]), sense)
    sense = BARE.sub(lambda m: pinyin(m[0].replace("-", " ")), sense)
    return re.sub(r"[^\s|]+\|([^\s|]+)", r"\1", sense).strip()


Readings = dict[str, list[str]]


def add(readings: Readings, more: Readings) -> None:
    for sound, senses in more.items():
        have = readings.setdefault(sound, [])
        have += [s for s in senses if s not in have]


def build(path: Path) -> list[tuple[str, str]]:
    words: dict[str, Readings] = {}
    simplified: dict[str, list[str]] = {}
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            m = LINE.match(line)
            if not m or not HAN.search(m[2]):
                continue
            trad, simp = m[1].lower(), m[2].lower()
            senses = [c for s in m[4].split("/") if (c := clean(s))]
            if not senses:
                continue
            # "variant of 著|着" under 着 itself says nothing.
            if all(re.match(rf"(old )?variant of {re.escape(simp)}\b", s) for s in senses):
                continue
            add(words.setdefault(simp, {}), {pinyin(m[3]): senses})
            if trad != simp and simp not in simplified.setdefault(trad, []):
                simplified[trad].append(simp)

    def record(readings: Readings) -> str:
        # A surname or a place after the word it also is.
        order = sorted(readings.items(), key=lambda kv: kv[0][:1].isupper())
        return "\t".join(f"{sound}\t{'/'.join(senses)}" for sound, senses in order)

    out = {}
    for trad, simps in simplified.items():
        if trad not in words and len(simps) == 1:
            if simps[0] in words:
                out[trad] = simps[0]
            continue
        merged: Readings = {}
        for word in [trad, *simps]:
            add(merged, words.get(word, {}))
        out[trad] = record(merged)
    for word, readings in words.items():
        out.setdefault(word, record(readings))
    return sorted(out.items(), key=lambda kv: kv[0].encode("utf-8"))


def pack(records: list[tuple[str, str]]) -> bytes:
    data = bytearray()
    offsets = [0]
    for key, record in records:
        data += f"{key}\t{record}".encode()
        offsets.append(len(data))
    header = b"ECD1" + struct.pack("<I", len(records))
    return header + struct.pack(f"<{len(offsets)}I", *offsets) + bytes(data)


def main() -> int:
    ap = argparse.ArgumentParser(
        description="Builds the reader's offline Chinese-English dictionary."
    )
    ap.add_argument("source", type=Path, help="CC-CEDICT's .txt.gz")
    ap.add_argument("--out", type=Path, help="write the dictionary here (and FILE.gz)")
    args = ap.parse_args()
    records = build(args.source)
    blob = pack(records)
    packed = gzip.compress(blob, 9, mtime=0)
    links = sum(1 for _, r in records if "\t" not in r)
    print(
        f"{len(records)} records ({links} traditional links), "
        f"{len(blob) / 2**20:.1f} MB, {len(packed) / 2**20:.1f} MB gzipped"
    )
    found = dict(records)
    for probe in ("投靠", "朱", "着", "著", "東廠", "东厂", "女人", "西安", "t恤", "中华人民共和国"):
        print(f"  {probe}: {found.get(probe)!r}"[:230])
    if args.out:
        args.out.write_bytes(blob)
        args.out.with_suffix(args.out.suffix + ".gz").write_bytes(packed)
    return 0


if __name__ == "__main__":
    sys.exit(main())
