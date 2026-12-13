"""Builds the reader's offline English-Chinese dictionary from ECDICT.

ECDICT (github.com/skywind3000/ECDICT, MIT) has 770k rows; the reader needs
words a novel uses, their inflected forms and short phrases, with Chinese
glosses and a short English definition. The output is one file the app
downloads from Settings (book_lookup_settings.dart) and reads with binary
search (lib/modules/lookup/offline_dictionary.dart):

    "ECD1", u32 count, u32 offsets[count + 1], then UTF-8 records sorted by
    key: key \\t word \\t phonetic \\t translation \\t definition \\t base \\t forms

A record whose translation is empty points at [base] ("cyclers" -> "cycler");
[forms] are ECDICT's exchange codes for that relation (s plural, p past,
d past participle, i -ing, 3 third person, r comparative, t superlative).
Line breaks inside a field are stored as \\n.

    python -I tool/ecdict.py ECDICT/ecdict.csv            # stats only
    python -I tool/ecdict.py ECDICT/ecdict.csv --out FILE # also write
"""

from __future__ import annotations

import argparse
import csv
import gzip
import re
import struct
import sys
from pathlib import Path

WORD = re.compile(r"^[a-z][a-z'\-]*$")
# Phrasal verbs, which novels use and single words don't explain: a verb
# and one or two particles ("take off", "get away with").
PARTICLES = frozenset(
    [
        "about",
        "across",
        "after",
        "against",
        "ahead",
        "along",
        "apart",
        "around",
        "aside",
        "at",
        "away",
        "back",
        "by",
        "down",
        "for",
        "forth",
        "forward",
        "in",
        "into",
        "of",
        "off",
        "on",
        "onto",
        "out",
        "over",
        "past",
        "round",
        "through",
        "to",
        "together",
        "under",
        "up",
        "upon",
        "with",
        "without",
    ]
)
# A "(cycler 的复数)" or "( coach的复数形式 )" note: the base word is linked
# instead.
FORM_NOTE = re.compile(r"[（(]\s*[A-Za-z][^）)]*?的[^）)]*[）)]")


def clean_translation(text: str) -> str:
    lines = [ln.strip() for ln in text.split("\\n") if ln.strip()]
    plain = [ln for ln in lines if not ln.startswith("[网络]")]
    lines = (plain or lines)[:4]
    lines = [FORM_NOTE.sub("", ln).strip() for ln in lines]
    return "\\n".join(ln for ln in lines if ln)


def clean_definition(text: str) -> str:
    lines = [ln.strip() for ln in text.split("\\n") if ln.strip()]
    return "\\n".join(lines[:2])


def rank(row: dict) -> int:
    """Higher for words a learner meets more; picks between case variants."""
    score = 0
    if row["collins"]:
        score += 10 * int(row["collins"] or 0)
    if row["oxford"] == "1":
        score += 30
    if row["tag"]:
        score += 20
    for field in ("frq", "bnc"):
        value = int(row[field] or 0)
        if value:
            score += max(0, 50 - value // 1000)
    return score


def is_phrasal(key: str) -> bool:
    words = key.split(" ")
    return (
        1 < len(words) <= 3
        and WORD.match(words[0]) is not None
        and all(w in PARTICLES for w in words[1:])
    )


def build(csv_path: Path, phrases: bool, definitions: bool) -> list[tuple[str, str]]:
    """Common words in full; rarer ones with one line of Chinese; inflected
    forms as links to their base word; phrasal verbs and their forms."""
    csv.field_size_limit(10**8)
    entries: dict[str, tuple[int, str]] = {}
    links: dict[str, tuple[str, str]] = {}
    forms: dict[str, dict[str, str]] = {}
    with csv_path.open(encoding="utf-8", newline="") as f:
        for row in csv.DictReader(f):
            word = row["word"].strip()
            key = word.lower()
            phrase = phrases and is_phrasal(key)
            if not (WORD.match(key) or phrase):
                continue
            exchange = dict(
                part.split(":", 1) for part in row["exchange"].split("/") if ":" in part
            )
            base = exchange.get("0", "").lower()
            if base and base != key:
                # An inflected form: a link, unless it is common in itself.
                links.setdefault(key, (base, exchange.get("1", "")))
                if not rank(row):
                    continue
            translation = clean_translation(row["translation"])
            if not translation:
                continue
            score = rank(row)
            common = score > 0 or phrase
            if not common:
                # General words only: a specialist field's term ("[医] ...")
                # rarely turns up in a novel.
                if word != key or translation.startswith("["):
                    continue
                translation = translation.split("\\n")[0]
            record = "\t".join(
                [
                    word,
                    row["phonetic"].strip(),
                    translation,
                    clean_definition(row["definition"])
                    if definitions and common
                    else "",
                    base if base != key else "",
                    exchange.get("1", "") if base and base != key else "",
                ]
            )
            score += 1 if word == key else 0
            if key not in entries or score > entries[key][0]:
                entries[key] = (score, record)
            for code, form in exchange.items():
                if len(code) == 1 and code in "pdi3srt":
                    forms.setdefault(key, {})[code] = form
                    for one in form.split(","):
                        one = one.strip().lower()
                        if one and one != key and WORD.match(one):
                            links.setdefault(one, (key, code))
    # "took off" -> "take off": a phrasal verb's forms from its verb's.
    for key in [k for k in entries if " " in k]:
        verb, rest = key.split(" ", 1)
        for code, form in forms.get(verb, {}).items():
            if code in "pdi3":
                for one in form.split(","):
                    one = one.strip().lower()
                    if one and one != verb:
                        links.setdefault(f"{one} {rest}", (key, code))
    out = {key: record for key, (_, record) in entries.items()}
    for form, (base, codes) in links.items():
        if form not in out and base in out:
            out[form] = f"\t\t\t\t{base}\t{codes}"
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
        description="Builds the reader's offline English-Chinese dictionary."
    )
    ap.add_argument("csv", type=Path, help="ECDICT's ecdict.csv")
    ap.add_argument("--out", type=Path, help="write the dictionary here (and FILE.gz)")
    ap.add_argument("--no-phrases", action="store_true", help="single words only")
    ap.add_argument("--no-definitions", action="store_true", help="Chinese only")
    args = ap.parse_args()
    records = build(args.csv, not args.no_phrases, not args.no_definitions)
    blob = pack(records)
    packed = gzip.compress(blob, 9)
    links = sum(1 for _, r in records if r.startswith("\t\t\t\t"))
    print(
        f"{len(records)} records ({links} form links), "
        f"{len(blob) / 2**20:.1f} MB, {len(packed) / 2**20:.1f} MB gzipped"
    )
    for probe in (
        "coach",
        "coaches",
        "cyclers",
        "cycler",
        "perceived",
        "took off",
        "take off",
        "quay",
    ):
        hit = dict(records).get(probe)
        print(f"  {probe!r}: {hit!r}"[:160])
    if args.out:
        args.out.write_bytes(blob)
        args.out.with_suffix(args.out.suffix + ".gz").write_bytes(packed)
    return 0


if __name__ == "__main__":
    sys.exit(main())
