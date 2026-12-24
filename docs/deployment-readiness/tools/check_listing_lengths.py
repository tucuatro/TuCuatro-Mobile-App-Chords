#!/usr/bin/env python3
"""Check App Store Connect field lengths for the Chords Finder listing text files.
Counts Unicode characters (Apple limits are in characters). Read-only."""
import pathlib, sys

HERE = pathlib.Path(__file__).resolve().parent.parent / "listing"
LIMITS = {"name": 30, "subtitle": 30, "promo": 170, "keywords": 100, "whatsnew": 4000, "description": 4000}
STALE = ["guitar", "ukulele", "cavaquinho", "cuatro and more", "build 12"]

ok = True
print("| Locale | Field | Characters | Limit | Stale terms | Result |")
print("|---|---|---:|---:|---|---|")
for loc in ("en-CA", "es-MX"):
    for field, limit in LIMITS.items():
        text = (HERE / f"{loc}-{field}.txt").read_text(encoding="utf-8").rstrip("\n")
        n = len(text)
        stale = [w for w in STALE if w in text.lower()]
        if field == "keywords" and ", " in text:
            stale.append("space after comma")
        good = n <= limit and not stale and len(text) > 0
        ok &= good
        print(f"| {loc} | {field} | {n} | {limit} | {', '.join(stale) or 'none'} | {'PASS' if good else 'FAIL'} |")
print("ALL PASS" if ok else "FAIL")
sys.exit(0 if ok else 1)
