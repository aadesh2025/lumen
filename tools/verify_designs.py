#!/usr/bin/env python3
"""Render every design in a headless Xvfb window and check for QML errors / blank output."""
import json, os, subprocess, sys
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parent.parent
cat = json.loads((root / "themes" / "catalog.json").read_text())
harness = Path(os.environ.get("LUMEN_HARNESS", str(Path(__file__).resolve().parent.parent / "bin" / "lumen-qt6")))
out = Path(os.environ.get("LUMEN_SHOTS", "/tmp/opencode/lumen-shots"))
out.mkdir(parents=True, exist_ok=True)
env = os.environ.copy()
env.setdefault("DISPLAY", ":99")
env.update(QT_QPA_PLATFORM="xcb", QT_QUICK_BACKEND="opengl", LIBGL_ALWAYS_SOFTWARE="1")
fail = []
for t in cat:
    e = env.copy(); e["LUMEN_THEME"] = t["id"]
    shot = out / f"{t['id']}.png"
    r = subprocess.run([str(harness), "--qml", "sddm/lumen/Main.qml", "--out", str(shot),
                        "--root", str(root / "sddm" / "lumen"),
                        "--wait", "350", "--width", "480", "--height", "270"],
                       cwd=root, env=e, capture_output=True, text=True, timeout=30)
    err = r.stderr
    try:
        im = Image.open(shot).convert("RGB")
        distinct = len(set(list(im.getdata())[::50]))
    except Exception as exc:
        distinct = 0; err += f" image error: {exc}"
    bad = distinct <= 10 or "QML error" in err or "TypeError" in err or "Failed to deserialize" in err
    print(f"{'FAIL' if bad else 'OK  '} {t['id']:12} distinct={distinct}")
    if bad:
        fail.append((t["id"], err.strip()))
print(f"{len(cat) - len(fail)}/{len(cat)} designs OK")
for tid, err in fail:
    print("---", tid, "---\n", err[:800])
sys.exit(1 if fail else 0)
