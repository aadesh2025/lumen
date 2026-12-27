# Lumen

**Animated Linux login screen designs, ported to universal SDDM (Qt 6).**

Lumen is one SDDM Qt 6 theme that contains **39 animated login designs**: 18 original shader designs, 10 video-backed designs, and 11 hand-drawn anime/scene designs. It ships a small Qt 6 picker app and one `lumen` command, with a one-command installer that works on Arch, Debian, Ubuntu/Mint/Kali, Fedora and openSUSE (with systemd).

Your current desktop session is never interrupted. Changing a design affects the **next login** only.

## Screenshots

A few of the 39 designs (all rendered headlessly on Xvfb — never from a real login screen):

| | | |
|---|---|---|
| [![Star Sword](screenshots/star.png)](screenshots/star.png)<br>**Star Sword** · original | [![Koi Pond](screenshots/koi.png)](screenshots/koi.png)<br>**Koi Pond** · original | [![Orbit Sunrise](screenshots/spaceorbit.png)](screenshots/spaceorbit.png)<br>**Orbit Sunrise** · original |
| [![Rain Window](screenshots/realglass.png)](screenshots/realglass.png)<br>**Rain Window** · video | [![Gojo](screenshots/gojo.png)](screenshots/gojo.png)<br>**Gojo** · hand-drawn | [![Yuji](screenshots/yuji.png)](screenshots/yuji.png)<br>**Yuji** · hand-drawn |

See [THEMES.md](THEMES.md) for all 39 designs and their full-size previews, and [recordings/](recordings/) for short password animations (`star-success.mp4`, `koi-wrong.mp4`, `realglass-success.mp4`, `yuji-success.mp4`).

---

## Requirements

- A systemd-based Linux distribution (Arch, Debian 13+, Linux Mint/Kali, Fedora 41+, openSUSE Tumbleweed or similar).
- **SDDM 0.21+ with a Qt 6 greeter** (`QtVersion=6` is declared in `sddm/lumen/metadata.desktop`). The installer checks `sddm-greeter` for Qt 6 and stops with a clear message on Qt 5-only SDDM.
  - **Ubuntu 24.04 / Linux Mint 22 note:** their official repos ship SDDM 0.20 (Qt 5 greeter), so Lumen **cannot be used as the login screen there** without a newer SDDM from your distro's official repos. The theme itself is Qt 6.4-compatible and all 39 designs render on Ubuntu 24.04's Qt 6 libraries (verified in a sandbox), and `lumen test` works once the packages are installed.
- Official distro packages only. No AUR, no `curl | bash`, no downloaded scripts.

The installer installs the needed Qt 6, SDDM, FFmpeg and build packages using your distro's own package manager (`pacman`, `apt`, `dnf` or `zypper`).

### Resource usage (measured on the creator's PC)

Test system: **Intel i7 (12 threads), 32 GB RAM (~18 GB free), Intel graphics running the desktop; NVIDIA card idle.**

| Login page | RAM | CPU | Graphics chip (Intel iGPU) |
|---|---|---|---|
| Plain static page | about 310 MB | 0% | 0% |
| Animated, no video (Orbit Sunrise, Clear Shore) | about 300 MB | 1–1.5% | 41–70% |
| Animated, with video (Torii Mist, Rain Window, Burning King, Cosmic Energy) | about 620 MB | about 2% | 24–63% |
| After you log in | 0 | 0% | 0% |

Lumen only runs while the login screen is up. Once you log in, SDDM's greeter exits and Lumen uses **no RAM, CPU or GPU**. Numbers will vary with your screen resolution, refresh rate and graphics driver.

---

## One-command install

From the Lumen folder:

```bash
./install.sh
```

What it does (in small, clearly printed steps):

1. Detects your distro and active login manager (read-only).
2. Asks **yes/no** before changing anything (default is No).
3. Backs up any existing Lumen/SDDM files to `/var/lib/lumen/backups/`.
4. Installs official packages, compiles the Qt 6 runner, and installs the theme, app, command and menu icon.
5. Points SDDM at the Lumen theme (`/etc/sddm.conf.d/90-lumen.conf`).
6. Renders one design on a **virtual display (Xvfb)** to confirm it is not blank.
7. Asks a **second, separate confirmation** before switching your login manager to SDDM at the next boot. By default it does **not** touch your current login manager.
8. Rolls back its changes if any step fails.

Common options:

| Command | What it does |
|---|---|
| `./install.sh --dry-run` | Show every planned action without installing anything. |
| `./install.sh --yes` | Non-interactive install; **never** switches login manager unless `--switch` is also given. |
| `./install.sh --switch` | Also switch to SDDM at the next boot (still asks unless `--yes` is added). |
| `./install.sh --uninstall` | Remove the installed theme, app, command and menu entry; offers to restore your old login manager. |

Each `sudo` call is shown in the output. If passwordless sudo is off, the terminal asks for your password; Lumen never edits `/etc/sudoers`.

> **Take a Timeshift snapshot before and after installing**, especially before switching login managers.

---

## The `lumen` command

| Command | What it does |
|---|---|
| `lumen` | Opens the design picker app (click a design to preview it live). |
| `lumen list` | Lists all 39 designs with their id, name, type and license. |
| `lumen get` | Shows the design chosen for the next login. |
| `lumen set <id>` | Chooses a design (for example `lumen set star`). Takes effect next login. |
| `lumen test <id>` | Opens a safe preview window: type any password + Enter to unlock, or `wrong` to see the error animation. |
| `lumen undo` | Restores the previously chosen design. |
| `lumen update` | Pulls updates if this is a git checkout; otherwise tells you how to reinstall. Never pushes to GitHub. |
| `lumen uninstall` | Calls the installer's uninstall step (asks for confirmation). |
| `lumen doctor` | Read-only report: OS, paths, design count, shaders, Qt runner, and active login manager. |

User choices are saved in `theme.conf.user` (the SDDM override file), so the shipped `theme.conf` defaults stay untouched. Every `set` keeps a timestamped backup under `$XDG_STATE_HOME/lumen/backups` (default `~/.local/state/lumen/backups`).

---

## Safety and rescue

- Lumen **never** stops, restarts or disables a working `greetd` (or GDM/LightDM) unless you explicitly confirm the login-manager switch at the end of `install.sh`, and even then it only changes which service is enabled at the **next boot**.
- `lumen test` and the picker app run on your normal desktop in a window; they never replace your login screen or capture your real screen.
- Screenshots and recordings in this repository were rendered on a headless Xvfb display with a fake SDDM context (`tools/make_media.py`).

**If the login screen ever fails to appear:**

1. Press **Ctrl+Alt+F3** to open a text console and log in.
2. Restore your previous login manager (example for greetd):

   ```bash
   sudo systemctl disable sddm.service
   sudo systemctl enable greetd.service
   ```

3. Reboot, or restore a Timeshift snapshot.
4. Check the SDDM log with `journalctl -u sddm -b`.

To go back to SDDM's plain default theme without removing Lumen:

```bash
sudo mv /etc/sddm.conf.d/90-lumen.conf /etc/sddm.conf.d/90-lumen.conf.disabled
```

---

## Designing, previews and verification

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

### Sandbox verification results

Tested with real package installs and headless Xvfb renders inside `systemd-nspawn` containers (official distro images, host `greetd` untouched):

| Distro | SDDM greeter | Installer + CLI + preview | Notes |
|---|---|---|---|
| Arch Linux | 0.21 Qt 6 | Pass | Also live-installed on the host |
| Debian 13 (trixie) | 0.21 Qt 6 | Pass | — |
| Kali Rolling | 0.21 Qt 6 | Pass | — |
| Fedora 42 | 0.21 Qt 6 | Pass | — |
| openSUSE Tumbleweed | 0.21 Qt 6 | Pass | Uses `sddm-qt6` package |
| Ubuntu 24.04 | 0.20 Qt 5 | Guard stops cleanly | All 39 designs render on its Qt 6.4 libraries; SDDM 0.20 cannot load a Qt 6 theme |

---

## Credits and licensing

- The 18 original designs and the Lumen code are **GPL-3.0-or-later** (see `LICENSE`). Login-page animation creator credit: **M.S SREE AADESH**.
- The 10 video-backed designs and 11 JJK fan-art designs use separate terms (**free use, no selling, no ads**; owners keep their rights). See `LICENSE-ARTWORK.md` and `CREDITS.md` for details. Owner names/links for those artworks were not provided; none have been invented.
- Bundled fonts are shipped with their OFL-1.1 license text in `themes/fonts/`.

See `THEMES.md` for the full list of designs and `CONTRIBUTING.md` before opening a pull request.
