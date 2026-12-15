#!/usr/bin/env python3
"""Build the app's sky data (assets/data/*.json) from d3-celestial's GeoJSON.

    python3 tool/stars/build_star_data.py

Source: https://github.com/ofrohn/d3-celestial (BSD-3-Clause), pinned to one
commit so the output is reproducible. Underlying data (see its readme):
  stars          XHIP, an extended Hipparcos compilation (VizieR V/137D), mag <= 6
  proper names   IAU Working Group on Star Names, via starnames.json
  constellations IAU constellation page; lines/name positions adapted by the
                 d3-celestial author; Korean names from Wikipedia
Downloads are cached in tool/stars/cache/ (git-ignored). Standard library only.

Output (compact JSON, RA/Dec in degrees, epoch J2000):
  stars.json           {"v":1,"stars":[[hip, ra, dec, mag, bv], ...]}  brightest first
  star_names.json      {"<hip>": "Sirius", ...}                        IAU proper names
  constellations.json  [{"id","la","en","ko","ra","dec","lines":[[[ra,dec],...]]}]
"""
import json
import urllib.request
from pathlib import Path

COMMIT = "7e720a3de062059d4c5400a379146a601d9010e0"
BASE = f"https://raw.githubusercontent.com/ofrohn/d3-celestial/{COMMIT}/data/"
FILES = ["stars.6.json", "starnames.json", "constellations.json", "constellations.lines.json"]

ROOT = Path(__file__).resolve().parents[2]
CACHE = Path(__file__).resolve().parent / "cache"
OUT = ROOT / "assets" / "data"


def fetch(name: str):
    CACHE.mkdir(exist_ok=True)
    path = CACHE / name
    if not path.exists():
        with urllib.request.urlopen(BASE + name) as r:
            path.write_bytes(r.read())
    return json.loads(path.read_text(encoding="utf-8"))


def ra(lon: float) -> float:
    """GeoJSON longitude (-180..180) -> right ascension (0..360)."""
    return round(lon % 360.0, 4)


def dump(name: str, data) -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    text = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    (OUT / name).write_text(text + "\n", encoding="utf-8")
    print(f"{name}: {len(text) / 1024:.0f} KB")


def main() -> None:
    stars = []
    for f in fetch("stars.6.json")["features"]:
        lon, lat = f["geometry"]["coordinates"]
        p = f["properties"]
        try:
            bv = round(float(p["bv"]), 2)
        except (TypeError, ValueError):
            bv = 0.0  # unknown colour -> neutral white
        stars.append([int(f["id"]), ra(lon), round(lat, 4), round(float(p["mag"]), 2), bv])
    stars.sort(key=lambda s: (s[3], s[0]))
    dump("stars.json", {"v": 1, "stars": stars})

    present = {str(s[0]) for s in stars}
    names = {k: v["name"] for k, v in fetch("starnames.json").items() if v.get("name") and k in present}
    dump("star_names.json", names)

    # Serpens appears twice (Caput / Cauda): one entry, lines merged.
    lines: dict[str, list] = {}
    for f in fetch("constellations.lines.json")["features"]:
        poly = lines.setdefault(f["id"], [])
        for part in f["geometry"]["coordinates"]:
            poly.append([[ra(x), round(y, 4)] for x, y in part])
    cons: dict[str, dict] = {}
    for f in fetch("constellations.json")["features"]:
        p = f["properties"]
        if f["id"] in cons:
            continue
        lon, lat = f["geometry"]["coordinates"]
        cons[f["id"]] = {
            "id": f["id"], "la": p["la"], "en": p["en"], "ko": p["ko"],
            "ra": ra(lon), "dec": round(lat, 4), "lines": lines.get(f["id"], []),
        }
    dump("constellations.json", sorted(cons.values(), key=lambda c: c["id"]))
    print(f"{len(stars)} stars, {len(names)} named, {len(cons)} constellations")


if __name__ == "__main__":
    main()
