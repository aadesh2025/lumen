#!/usr/bin/env python3
"""Generate screenshots and short password-animation recordings on a headless Xvfb display.

Never captures the real screen or a real login session.
Requires: Xvfb, the built lumen-qt6 runner, ffmpeg, and Python Pillow (for screenshots).
"""
import json, os, subprocess, sys, tempfile, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BIN = ROOT / "bin" / "lumen-qt6"
THEME = ROOT / "sddm" / "lumen"
SHOTS = ROOT / "screenshots"
CLIPS = ROOT / "recordings"
CAT = json.loads((ROOT / "themes" / "catalog.json").read_text())

env = os.environ.copy()
env.update(QT_QPA_PLATFORM="xcb", QT_QUICK_BACKEND="opengl", LIBGL_ALWAYS_SOFTWARE="1")


def xvfb():
    for d in range(90, 120):
        if not Path(f"/tmp/.X{d}-lock").exists():
            p = subprocess.Popen(["Xvfb", f":{d}", "-screen", "0", "1280x720x24", "-nolisten", "tcp"],
                                 stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            for _ in range(30):
                if Path(f"/tmp/.X11-unix/X{d}").exists():
                    e = env.copy(); e["DISPLAY"] = f":{d}"
                    return p, e
                time.sleep(0.1)
            p.terminate()
            p.wait(timeout=5)
    raise RuntimeError("No free Xvfb display")


def run(cmd, e, timeout=40):
    r = subprocess.run(cmd, env=e, capture_output=True, text=True, timeout=timeout)
    if r.returncode != 0:
        print(r.stderr[-1200:], file=sys.stderr)
        raise RuntimeError(f"failed: {' '.join(map(str, cmd))}")
    return r


def main():
    if not BIN.exists():
        sys.exit("Build the runner first: ./tools/build.sh")
    SHOTS.mkdir(exist_ok=True)
    CLIPS.mkdir(exist_ok=True)
    p, e = xvfb()
    try:
        for t in CAT:
            te = e.copy(); te["LUMEN_THEME"] = t["id"]
            out = SHOTS / f"{t['id']}.png"
            run([str(BIN), "--root", str(THEME), "--out", str(out),
                 "--wait", "650", "--width", "960", "--height", "540"], te)
            print("shot", t["id"])
        clips = [
            ("star-success", "star", "hello", False),
            ("koi-wrong", "koi", "secret", True),
            ("realglass-success", "realglass", "hello", False),
            ("yuji-success", "yuji", "hello", False),
        ]
        for name, tid, typed, fail in clips:
            te = e.copy(); te["LUMEN_THEME"] = tid
            if fail: te["LUMEN_LOGIN_FAIL"] = "1"
            with tempfile.TemporaryDirectory() as td:
                run([str(BIN), "--root", str(THEME), "--frame-dir", td, "--frames", "22",
                     "--width", "640", "--height", "360", "--type", typed, "--enter"], te)
                out = CLIPS / f"{name}.mp4"
                run(["ffmpeg", "-loglevel", "error", "-y", "-framerate", "8",
                     "-i", f"{td}/frame-%03d.png", "-map_metadata", "-1",
                     "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "25", str(out)], e)
            print("clip", name)
    finally:
        p.terminate()
        p.wait(timeout=5)
    print(f"Done: {len(list(SHOTS.glob('*.png')))} screenshots, {len(list(CLIPS.glob('*.mp4')))} recordings")


if __name__ == "__main__":
    main()
