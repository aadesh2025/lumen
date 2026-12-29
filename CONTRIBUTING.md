# Contributing to Lumen

Thanks for helping share Lumen designs! Please keep these guardrails so the project stays safe to install and legal to redistribute.

## Share a design or a fix

1. On GitHub, press **Fork** to make your own copy of Lumen.
2. Download your copy and make a branch (a separate line of work): `git clone https://github.com/<your-name>/lumen && cd lumen && git switch -c my-design`
3. Make your change, then run the checks below.
4. Upload it: `git add -A && git commit -m "Add my design" && git push -u origin my-design`
5. On GitHub, press **Compare & pull request**. GitHub runs the automatic checks, and the maintainer reviews it before anything is accepted.

## Rules

1. **Only share what you may share.** Send work you made, or work whose owner gave you permission. Say which in the pull request. Code and original designs you contribute are licensed GPL-3.0-or-later.
2. **Never include private data:** home folder paths, usernames, e-mail or IP addresses, serial numbers, keys, or captures of your real screen.
3. **Never touch** partitions, filesystems, `fstab`, GRUB, bootloader/EFI, firmware, or `/etc/sudoers*`.
4. **Keep your working login screen** while developing. Preview with `lumen test <id>` or `python3 tools/verify_designs.py`.
5. **Strip video metadata** (hidden details saved inside the file) before adding an `.mp4`:
   ```bash
   ffmpeg -i input.mp4 -map_metadata -1 -c copy output.mp4
   ```
6. **Credit correctly.** Never invent an owner name or link. If the owner is unknown, write `Not provided` in `CREDITS.md`.
7. **Fonts** must include their own licence file (see `themes/fonts/FONTS.md`).

## Adding a new design

1. Add the compiled shader to `themes/built/<id>.qsb` (build from `themes/<id>.frag` with `./themes/build.sh`) or add a video under `themes/video/` (metadata stripped).
2. Add one entry to `themes/catalog.json` with: `id`, `name`, `about`, `shader`/`video`, colors, `type` (`original`, `video` or `fan-art`), `license`, and `credit` (your name or nickname).
3. Regenerate the QML catalog: `python3 tools/gen_catalog.py`.
4. Add a screenshot `screenshots/<id>.png` (headless render only) and a row in `THEMES.md`.
5. Verify every design still renders: `python3 tools/verify_designs.py` and `python3 tools/check_privacy.py`.

## Check commands (beginner notes)

| Command | What it does |
|---|---|
| `./tools/build.sh` | Compiles the Qt 6 preview/runner program from `tools/qt/`. |
| `python3 tools/gen_catalog.py` | Rebuilds `sddm/lumen/Catalog.qml` from `themes/catalog.json`. |
| `python3 tools/verify_designs.py` | Renders all 39 designs on a virtual display and reports any errors. |
| `./tests/run.sh` | Runs the command-line, login and design tests with a stand-in SDDM. Needs `Xvfb` and Qt 6's `qmltestrunner`. |
| `python3 tools/check_privacy.py` | Checks for private data, video metadata, and catalog/file consistency. |
| `python3 tools/make_media.py` | Regenerates screenshots and short password-animation recordings on Xvfb. |
| `./tools/sandbox_test.sh <distro>` | Installs and smoke-tests Lumen inside an isolated official-distro container. |

## Pull request checklist

- [ ] `python3 tools/verify_designs.py` reports all designs OK.
- [ ] `python3 tools/check_privacy.py` passes with 0 issues.
- [ ] New design has a catalog entry, credit, license, and screenshot.
- [ ] No real screen captures, no personal data, no metadata in videos.
- [ ] `install.sh --dry-run` still works on the supported package managers.

## How the project is built

- `themes/catalog.json` is the single source of truth for all 39 designs (id, description, colors, shader, credits).
- `tools/gen_catalog.py` regenerates `sddm/lumen/Catalog.qml` from that catalog.
- `themes/build.sh` compiles all 39 `.frag` shaders to prebuilt `.qsb` files in `themes/built/` using Qt's `qsb` tool (set `QSB=/path/to/qsb` if needed). Prebuilt `.qsb` files are shipped, so end users do **not** need `qsb`.
- `tools/build.sh` compiles the Qt 6 runner (`bin/lumen-qt6`) used by both the picker app and `lumen test`.
- `tools/verify_designs.py` renders all 39 designs headlessly and checks for QML errors or blank frames.
- `tools/make_media.py` regenerates `screenshots/` (39 PNGs) and `recordings/` (short password animations) on Xvfb.
- `tools/check_privacy.py` checks for private data, video metadata, and catalog/file consistency before sharing.
- `tools/sandbox_test.sh` runs the full installer and CLI checks inside an isolated `systemd-nspawn` container built from an official distro OCI image (`sudo -n ./tools/sandbox_test.sh <arch|debian|ubuntu|kali|fedora|suse>`). It never changes your host login manager or disk setup.

Run them like this:

```bash
./tools/build.sh
python3 tools/verify_designs.py
python3 tools/make_media.py
python3 tools/check_privacy.py
```
