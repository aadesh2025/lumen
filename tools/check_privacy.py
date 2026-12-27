#!/usr/bin/env python3
"""PR guardrail: check for private data, video metadata, and catalog/file consistency.

Read-only. Run before committing or sharing: python3 tools/check_privacy.py
"""
import json, re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
issues = []
TEXT_EXT = {".md", ".json", ".qml", ".sh", ".py", ".cpp", ".h", ".txt",
            ".desktop", ".glsl", ".frag", ".conf", ".standalone"}

EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
HOME = re.compile(r"/(?:home|Users)/([A-Za-z0-9_.-]+)")
IPV4 = re.compile(r"\b(?:(?:25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(?:25[0-5]|2[0-4]\d|1?\d?\d)\b")
SECRETS = re.compile(r"(?:BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY|api[_-]?key\s*=|password\s*=|token\s*=)", re.I)


def check_text():
    for p in sorted(ROOT.rglob("*")):
        if not p.is_file() or p.suffix.lower() not in TEXT_EXT:
            continue
        if "backups" in p.parts or ".git" in p.parts or p.name == "check_privacy.py":
            continue
        try:
            text = p.read_text(errors="replace")
        except OSError:
            continue
        for n, line in enumerate(text.splitlines(), 1):
            if "M.S SREE AADESH" in line:  # intentional creator credit
                continue
            low = line.lower()
            if "aadesh" in low.replace("github.com/aadesh2025/lumen", ""):  # the public repo address is fine
                issues.append(f"{p.relative_to(ROOT)}:{n}: personal name found")
            for m in EMAIL.finditer(line):
                issues.append(f"{p.relative_to(ROOT)}:{n}: e-mail-like string: {m.group(0)}")
            for m in HOME.finditer(line):
                if m.group(1) != "preview":
                    issues.append(f"{p.relative_to(ROOT)}:{n}: personal home path: {m.group(0)}")
            for m in IPV4.finditer(line):
                issues.append(f"{p.relative_to(ROOT)}:{n}: IP-like string: {m.group(0)}")
            if SECRETS.search(line) and "lumen-qt6.cpp" not in str(p):
                issues.append(f"{p.relative_to(ROOT)}:{n}: possible secret/credential text")


def check_videos():
    for p in sorted((ROOT / "themes" / "video").glob("*.mp4")):
        r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format_tags",
                            "-of", "default=noprint_wrappers=1", str(p)],
                           capture_output=True, text=True)
        tags = [ln for ln in r.stdout.splitlines()
                if ln.startswith("TAG:") and not ln.startswith(("TAG:major_brand=", "TAG:minor_version=", "TAG:compatible_brands="))]
        if tags:
            issues.append(f"{p.relative_to(ROOT)}: video metadata not stripped: {'; '.join(tags)[:160]}")


def check_catalog():
    cat = json.loads((ROOT / "themes" / "catalog.json").read_text())
    ids = [t["id"] for t in cat]
    if len(ids) != len(set(ids)):
        issues.append("catalog.json: duplicate design ids")
    shaders = set()
    videos = set()
    for t in cat:
        tid = t["id"]
        rel = t.get("shader") or f"built/{tid}.qsb"
        shader = ROOT / "themes" / rel
        if not shader.is_file():
            issues.append(f"catalog {tid}: missing shader {rel}")
        else:
            shaders.add(shader.resolve())
        if t.get("video"):
            vp = ROOT / "themes" / "video" / f"{t['video']}.mp4"
            if not vp.is_file():
                issues.append(f"catalog {tid}: missing video {vp.name}")
            else:
                videos.add(vp.resolve())
        if not (ROOT / "screenshots" / f"{tid}.png").is_file():
            issues.append(f"catalog {tid}: missing screenshot")
        if not str(t.get("credit") or "").strip():
            issues.append(f"catalog {tid}: missing credit")
        if not str(t.get("license") or "").strip():
            issues.append(f"catalog {tid}: missing license")
        if t.get("type") not in ("original", "video", "fan-art"):
            issues.append(f"catalog {tid}: unexpected type {t.get('type')}")
    for p in (ROOT / "themes" / "built").glob("*.qsb"):
        if p.resolve() not in shaders:
            issues.append(f"unreferenced shader: {p.relative_to(ROOT)}")
    for p in (ROOT / "themes" / "video").glob("*.mp4"):
        if p.resolve() not in videos:
            issues.append(f"unreferenced video: {p.relative_to(ROOT)}")
    print(f"Catalog: {len(cat)} designs, {len(shaders)} shaders, {len(videos)} videos")


def main():
    check_text()
    check_videos()
    check_catalog()
    if issues:
        print(f"\nFAILED: {len(issues)} issue(s)")
        for i in issues[:60]:
            print(" -", i)
        return 1
    print("PASS: no private data, no video metadata, catalog consistent")
    return 0


if __name__ == "__main__":
    sys.exit(main())
