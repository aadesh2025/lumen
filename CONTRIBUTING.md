# Contributing to Lumen

Thanks for helping share Lumen designs! Please keep these guardrails so the project stays safe to install and legal to redistribute.

## Before you open a pull request

1. **Take a Timeshift snapshot** before testing installer or login-manager changes.
2. **Never include private data.** No personal home paths, usernames, e-mail addresses, phone numbers, IP addresses, MAC addresses, serial numbers, private keys, or real screen/hyprlock captures. Run `python3 tools/check_privacy.py` before pushing; it must pass.
3. **Never touch** partitions, filesystems, `fstab`, GRUB, bootloader/EFI, firmware, or `/etc/sudoers*`. Hardware access is read-only.
4. **Do not change, restart or disable a working `greetd`** (or any working display manager) while developing. Test on Xvfb with `lumen test <id>` or `python3 tools/verify_designs.py`.
5. **Strip video metadata** before adding or editing an `.mp4`:
   ```bash
   ffmpeg -i input.mp4 -map_metadata -1 -c copy output.mp4
   ```
6. **Credit correctly.** Never invent an owner name, link or e-mail for artwork. If the owner is unknown, use `Not provided` in `CREDITS.md` and `No owner name/link provided` in `themes/catalog.json`. Original code/shaders are GPL-3.0-or-later; video and JJK fan art follow `LICENSE-ARTWORK.md` (free use, no selling, no ads).
7. **Fonts** must include their license text (see `themes/fonts/FONTS.md`).
8. **Do not push or publish** anything until the project owner explicitly says yes. Lumen's own `lumen update` never pushes.

## Adding a new design

1. Add the compiled shader to `themes/built/<id>.qsb` (build from `themes/<id>.frag` with `./themes/build.sh`) or add a video under `themes/video/` (metadata stripped).
2. Add one entry to `themes/catalog.json` with: `id`, `name`, `about`, `shader`/`video`, colors, `type` (`original`, `video` or `fan-art`), `license`, and `credit`.
3. Regenerate the QML catalog: `python3 tools/gen_catalog.py`.
4. Add a screenshot `screenshots/<id>.png` (headless render only) and a row in `THEMES.md`.
5. Verify every design still renders: `python3 tools/verify_designs.py` and `python3 tools/check_privacy.py`.

## Check commands (beginner notes)

| Command | What it does |
|---|---|
| `./tools/build.sh` | Compiles the Qt 6 preview/runner program from `tools/qt/`. |
| `python3 tools/gen_catalog.py` | Rebuilds `sddm/lumen/Catalog.qml` from `themes/catalog.json`. |
| `python3 tools/verify_designs.py` | Renders all 39 designs on a virtual display and reports any errors. |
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
