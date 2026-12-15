#!/usr/bin/env python3
"""Turn the markdown stories in content/stories/<lang>/ into the app's JSON.

    python3 tool/stories/build_stories.py

Authors write markdown (easy to edit and review); the app reads JSON. Output:
  assets/stories/<lang>/<id>.json   one story
  assets/stories/<lang>/index.json  the list the app shows (id, title, culture,
                                    constellations, minutes, rev, file)

`rev` (the "판" line) goes up whenever a story's text changes — it lets a later
static-hosted update (conventions: no server, no tracking) tell which stories
are newer than the bundled ones.

Markdown format (see content/stories/ko/*.md):
  # Title
  - 문화: 서양 | 한국          (-> culture: western | korean)
  - 별자리: Cas, Cet, ...      (IAU abbreviations the story is about)
  - 분량: 4                    (minutes)
  - 판: 1                      (rev)
  - 하늘 때: 01-15 22:00       (month-day hh:mm, observer's local time: when the story's sky is drawn;
                                a scene may override with 때=...)
  (any other "- ..." line is a free note and ignored)
  ---
  ## 1. Scene title
  ▸하늘: 별자리=Cas,Per; 별=14576; 설명=short caption     (별 and 설명 optional)
  Paragraph.  (blank line between paragraphs)
  ## 부모님께 ...
  **Title** — text            (starts a note; following "- " bullets join it)

Validation: every constellation id and star number must exist in assets/data.
Standard library only.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "content" / "stories"
OUT = ROOT / "assets" / "stories"
DATA = ROOT / "assets" / "data"

CULTURES = {"서양": "western", "한국": "korean"}


def fail(file: Path, msg: str):
    sys.exit(f"{file.relative_to(ROOT)}: {msg}")


TIME = re.compile(r"^(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01]) ([01]\d|2[0-3]):[0-5]\d$")


def check_time(file: Path, value: str) -> str:
    if not TIME.match(value):
        fail(file, f"때는 '월-일 시:분' 형식이어야 합니다: {value}")
    return value


def parse_cue(file: Path, line: str, constellations: set, hips: set) -> dict:
    cue = {"constellations": [], "stars": [], "caption": "", "time": None}
    for part in line.split(":", 1)[1].split(";"):
        key, _, value = part.strip().partition("=")
        key, value = key.strip(), value.strip()
        if key == "별자리":
            cue["constellations"] = [v.strip() for v in value.split(",") if v.strip()]
        elif key == "별":
            cue["stars"] = [int(v) for v in value.split(",") if v.strip()]
        elif key == "설명":
            cue["caption"] = value
        elif key == "때":
            cue["time"] = check_time(file, value)
        elif key:
            fail(file, f"알 수 없는 하늘 표기 항목: {key}")
    for c in cue["constellations"]:
        if c not in constellations:
            fail(file, f"없는 별자리 약호: {c}")
    for h in cue["stars"]:
        if h not in hips:
            fail(file, f"없는 별 번호(HIP): {h}")
    if not cue["constellations"] and not cue["stars"]:
        fail(file, "하늘 표기에 별자리나 별이 하나는 있어야 합니다")
    return cue


def paragraphs(lines: list) -> list:
    out, cur = [], []
    for ln in lines + [""]:
        if ln.strip():
            cur.append(ln.strip())
        elif cur:
            out.append(" ".join(cur))
            cur = []
    return out


def parse(file: Path, constellations: set, hips: set, lang: str = "ko") -> dict:
    lines = file.read_text(encoding="utf-8").splitlines()
    if not lines or not lines[0].startswith("# "):
        fail(file, "첫 줄은 '# 제목'이어야 합니다")
    story = {"v": 1, "lang": lang, "id": file.stem, "title": lines[0][2:].strip(), "scenes": [], "parents": []}
    meta, i = {}, 1
    while i < len(lines) and lines[i].strip() != "---":
        m = re.match(r"-\s*([^:]+):\s*(.*)$", lines[i])
        if m:
            meta[m.group(1).strip()] = m.group(2).strip()
        i += 1
    body = lines[i + 1:]
    culture = meta.get("문화")
    if culture not in CULTURES:
        fail(file, "'- 문화:'는 서양 또는 한국")
    story["culture"] = CULTURES[culture]
    story["constellations"] = [c.strip() for c in meta.get("별자리", "").split(",") if c.strip()]
    for c in story["constellations"]:
        if c not in constellations:
            fail(file, f"없는 별자리 약호: {c}")
    story["minutes"] = int(meta.get("분량", "0")) or fail(file, "'- 분량:' 필요")
    story["rev"] = int(meta.get("판", "1"))
    story["skyTime"] = check_time(file, meta["하늘 때"]) if "하늘 때" in meta else None

    sections, current = [], None
    for ln in body:
        if ln.startswith("## "):
            current = {"heading": ln[3:].strip(), "lines": []}
            sections.append(current)
        elif current is not None:
            current["lines"].append(ln)
    for sec in sections:
        if sec["heading"].startswith(("부모님께", "For parents")):
            note = None
            for ln in sec["lines"]:
                s = ln.strip()
                if not s or s == "---" or s.startswith(("*초안", "*Draft")):
                    continue
                m = re.match(r"\*\*(.+?)\*\*\s*—\s*(.*)$", s)
                if m:
                    note = {"title": m.group(1), "body": [m.group(2)] if m.group(2) else []}
                    story["parents"].append(note)
                elif s.startswith("- ") and note is not None:
                    note["body"].append(s[2:].strip())
                elif note is not None:
                    note["body"].append(s)
            continue
        title = re.sub(r"^\d+\.\s*", "", sec["heading"])
        cue, text_lines = None, []
        for ln in sec["lines"]:
            if ln.startswith("▸하늘:"):
                cue = parse_cue(file, ln, constellations, hips)
            elif ln.strip() != "---":
                text_lines.append(ln)
        if cue is None:
            fail(file, f"장면 '{title}'에 ▸하늘 표기가 없습니다")
        text = paragraphs(text_lines)
        if not text:
            fail(file, f"장면 '{title}'에 본문이 없습니다")
        story["scenes"].append({"title": title, "text": text, "sky": cue})
    if not story["scenes"]:
        fail(file, "장면이 없습니다")
    if not story["parents"]:
        fail(file, "'## 부모님께' (영어는 '## For parents') 구역이 없습니다")
    return story


def dump(path: Path, data) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")


def main() -> None:
    constellations = {c["id"] for c in json.loads((DATA / "constellations.json").read_text(encoding="utf-8"))}
    hips = {row[0] for row in json.loads((DATA / "stars.json").read_text(encoding="utf-8"))["stars"]}
    for lang_dir in sorted(p for p in SRC.iterdir() if p.is_dir()):
        index = []
        for file in sorted(lang_dir.glob("*.md")):
            story = parse(file, constellations, hips, lang_dir.name)
            dump(OUT / lang_dir.name / f"{story['id']}.json", story)
            index.append({k: story[k] for k in ("id", "title", "culture", "constellations", "minutes", "rev")}
                         | {"file": f"{story['id']}.json"})
            print(f"{lang_dir.name}/{story['id']}: {len(story['scenes'])} scenes")
        dump(OUT / lang_dir.name / "index.json", {"v": 1, "stories": index})


if __name__ == "__main__":
    main()
