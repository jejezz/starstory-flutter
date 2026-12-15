#!/usr/bin/env python3
"""Helper for story authors (Seoul sky).

    python3 tool/stories/sky_check.py ids                    # all 88 constellation ids with names
    python3 tool/stories/sky_check.py star <name-part>       # Hipparcos numbers of named stars (e.g. Algol)
    python3 tool/stories/sky_check.py alt "08-10 21:00" Lyr Aql Cyg   # altitude of each constellation's centre
                                                             # at that Seoul local time (year 2026)

Every scene's focus view must have its centre above 5 degrees; aim for 15+ so the picture is comfortable.
Approximate (no precession), good to about a degree.
"""
import json, math, sys
from datetime import datetime, timedelta, timezone
from pathlib import Path

DATA = Path(__file__).resolve().parents[2] / "assets" / "data"
LAT, LON = 37.5665, 126.9780


def alt(ra, dec, local: datetime) -> float:
    utc = local - timedelta(hours=9)
    jd = (utc.replace(tzinfo=timezone.utc).timestamp()) / 86400.0 + 2440587.5
    d = jd - 2451545.0
    gmst = (280.46061837 + 360.98564736629 * d) % 360.0
    ha = math.radians((gmst + LON - ra) % 360.0)
    la, de = math.radians(LAT), math.radians(dec)
    return math.degrees(math.asin(math.sin(la) * math.sin(de) + math.cos(la) * math.cos(de) * math.cos(ha)))


def main():
    cons = json.loads((DATA / "constellations.json").read_text(encoding="utf-8"))
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "ids":
        for c in cons:
            print(c["id"], c["en"], c["ko"])
    elif cmd == "star":
        names = json.loads((DATA / "star_names.json").read_text(encoding="utf-8"))
        q = sys.argv[2].lower()
        for hip, n in names.items():
            if q in n.lower():
                print(hip, n)
    elif cmd == "alt":
        t = datetime.strptime("2026-" + sys.argv[2], "%Y-%m-%d %H:%M")
        by = {c["id"]: c for c in cons}
        for cid in sys.argv[3:]:
            c = by[cid]
            a = alt(c["ra"], c["dec"], t)
            print(f"{cid}: altitude {a:5.1f} deg {'OK' if a > 15 else ('LOW' if a > 5 else 'NOT VISIBLE')}")
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
