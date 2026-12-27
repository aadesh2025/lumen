#!/bin/bash
# Lumen — one-command installer for the SDDM Qt 6 theme and the lumen app.
# Only uses official distro packages; never downloads scripts or uses the AUR.
# Never stops or restarts the login manager you are currently using.
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
THEME_DST="/usr/share/sddm/themes/lumen"
APP_DST="/usr/local/share/lumen"
BIN_DST="/usr/local/bin"
DM_FILE="/var/lib/lumen/dm-switch"
SDDM_CONF="/etc/sddm.conf.d/90-lumen.conf"

DRY=0; YES=0; SWITCH=0; UNINSTALL=0
for a in "$@"; do
    case "$a" in
        --dry-run) DRY=1 ;;
        --yes|-y) YES=1 ;;
        --switch) SWITCH=1 ;;   # switch login manager at next boot (still asks unless --yes)
        --uninstall) UNINSTALL=1 ;;
        --help|-h) sed -n '2,12p' "$0"; exit 0 ;;
        *) echo "installer: unknown option: $a" >&2; exit 2 ;;
    esac
done

say()  { printf '  %s\n' "$*"; }
step() { printf '\n== %s ==\n' "$*"; }
warn() { printf 'installer: %s\n' "$*" >&2; }
die()  { printf 'installer: %s\n' "$*" >&2; exit 1; }

run() {
    if [ "$DRY" = 1 ]; then say "[dry-run] $*"; else "$@"; fi
}
confirm() {
    # Default answer is No, so nothing surprising happens.
    [ "$YES" = 1 ] && return 0
    printf '%s [y/N] ' "$1"
    read -r ans || return 1
    [[ "$ans" =~ ^[Yy]$ ]]
}

if [ "$(id -u)" = 0 ]; then SUDO=""
elif sudo -n true 2>/dev/null; then SUDO="sudo -n"
else SUDO="sudo"
fi
asroot() { run $SUDO "$@"; }

detect_os() {
    . /etc/os-release
    local id="${ID:-}" like="${ID_LIKE:-}"
    case "$id" in
        arch|manjaro|endeavouros|cachyos) echo arch ;;
        debian|ubuntu|linuxmint|pop|kali|neon|raspbian) echo debian ;;
        fedora|rhel|centos|rocky|almalinux|nobara) echo fedora ;;
        opensuse*|sles) echo suse ;;
        *)
            case "$like" in
                *arch*) echo arch ;;
                *debian*) echo debian ;;
                *rhel*|*fedora*) echo fedora ;;
                *suse*) echo suse ;;
                *) echo "unknown ($PRETTY_NAME)" ;;
            esac ;;
    esac
}

deps_for() {
    case "$1" in
        arch)   echo "sddm qt6-base qt6-declarative qt6-multimedia qt6-shadertools ffmpeg python3 cmake make gcc xorg-server-xvfb" ;;
        debian) echo "sddm qt6-base-dev qt6-declarative-dev qt6-multimedia-dev qml6-module-qtqml-workerscript qml6-module-qtquick qml6-module-qtquick-window qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtmultimedia ffmpeg python3 cmake make g++ xvfb" ;;
        fedora) echo "sddm qt6-qtbase-devel qt6-qtdeclarative-devel qt6-qtmultimedia-devel qt6-qtshadertools ffmpeg python3 cmake make gcc-c++ xorg-x11-server-Xvfb" ;;
        suse)   echo "sddm-qt6 qt6-base-devel qt6-declarative-devel qt6-multimedia-devel qt6-shadertools-devel ffmpeg python3 cmake make gcc xorg-x11-server-Xvfb" ;;
    esac
}

install_deps() {
    local os="$1" pkgs; pkgs="$(deps_for "$os")"
    step "Installing official packages ($os)"
    say "Packages: $pkgs"
    case "$os" in
        arch)   asroot pacman -S --needed --noconfirm $pkgs ;;
        debian) asroot apt-get update; asroot env DEBIAN_FRONTEND=noninteractive apt-get install -y $pkgs ;;
        fedora) asroot dnf install -y $pkgs ;;
        suse)   asroot zypper --non-interactive install $pkgs ;;
    esac
}

active_dm() {
    local dm
    for dm in sddm greetd gdm gdm3 lightdm lxdm xdm slim; do
        if [ "$(systemctl is-active "$dm.service" 2>/dev/null || true)" = active ]; then
            echo "$dm"; return 0
        fi
    done
    echo ""
}

# SDDM 0.20 ships a Qt 5 greeter; SDDM 0.21+ either links its greeter to Qt 6
# or provides a separate sddm-greeter-qt6 binary (Arch). Refuse to install a
# QtVersion=6 login theme when no Qt 6 greeter exists.
check_sddm_qt6() {
    local g found=0
    for g in /usr/bin/sddm-greeter-qt6 "$(command -v sddm-greeter || echo /usr/bin/sddm-greeter)"; do
        [ -x "$g" ] || continue
        if ldd "$g" 2>/dev/null | grep -q 'libQt6Core\.so'; then found=1; break; fi
    done
    [ "$found" = 1 ] || die "No Qt 6 SDDM greeter found. Lumen needs SDDM 0.21+ with a Qt 6 greeter (sddm-greeter-qt6 or Qt 6-linked sddm-greeter). Ubuntu 24.04's official repo has SDDM 0.20 (Qt 5 only); use Debian 13, Fedora 41+, openSUSE Tumbleweed or Arch, or install a newer SDDM from your distro's official repos."
}

# --------------------------------- uninstall ---------------------------------
do_uninstall() {
    local old=""
    step "Lumen uninstall"
    say "This removes the Lumen theme, app and menu entry."
    say "Your current login session is untouched."
    if ! confirm "Remove Lumen?"; then say "Nothing removed."; exit 0; fi

    if [ -f "$DM_FILE" ] && [ "$DRY" = 0 ]; then
        old="$(tr -d '[:space:]' < "$DM_FILE")"
        if [ -n "$old" ] && [ "$old" != "sddm" ] && confirm "Restore $old as the default login manager at next boot?"; then
            asroot systemctl enable "$old.service"
            asroot systemctl disable sddm.service
            say "Restored $old.service (no service was stopped or restarted)."
        fi
    fi
    run $SUDO rm -f "$SDDM_CONF"
    run $SUDO rm -rf "$THEME_DST" "$APP_DST" "$BIN_DST/lumen" "$BIN_DST/lumen-qt6" \
                    /usr/local/share/applications/lumen.desktop \
                    /usr/local/share/icons/hicolor/scalable/apps/lumen.svg
    if [ "$DRY" = 0 ]; then
        command -v update-desktop-database >/dev/null 2>&1 && asroot update-desktop-database /usr/local/share/applications || true
        command -v gtk-update-icon-cache >/dev/null 2>&1 && asroot gtk-update-icon-cache -f -t /usr/local/share/icons/hicolor || true
    fi
    say "Lumen removed. Backups remain in /var/lib/lumen/backups."
    say "Take a Timeshift snapshot after any login-manager change."
}

# ---------------------------------- install -----------------------------------
do_install() {
    local os old newbackup created=() conf_user="" manifest="" XVFB_PID=""
    os="${LUMEN_OS_OVERRIDE:-$(detect_os)}"
    old="$(active_dm)"
    newbackup="/var/lib/lumen/backups/$(date +%Y%m%d%H%M%S)"
    manifest="$newbackup/manifest.txt"

    step "Preflight (read-only)"
    say "OS: $(. /etc/os-release; echo "${PRETTY_NAME:-unknown}")  ->  packaging: $os"
    say "systemd: $([ -d /run/systemd/system ] && echo yes || echo no)"
    say "Active login manager: ${old:-none detected}"
    say "Current Lumen design: $([ -f "$ROOT/sddm/lumen/theme.conf" ] && grep -E '^current=' "$ROOT/sddm/lumen/theme.conf" | cut -d= -f2 || echo star)"
    say "Theme source: $ROOT (39 designs)"
    [ "$os" != "unknown" ] || die "Unsupported distribution; Lumen targets Arch, Debian/Ubuntu/Mint/Kali, Fedora and openSUSE."
    [ -d /run/systemd/system ] || die "systemd is required."
    [ -f "$ROOT/sddm/lumen/Main.qml" ] || die "Theme source is incomplete."
    [ -f "$ROOT/bin/lumen" ] || die "lumen CLI is missing."
    [ -f "$ROOT/tools/qt/main.qml" ] || die "Lumen picker app is missing."

    step "What will be installed"
    say "Theme:        $THEME_DST"
    say "Commands:     $BIN_DST/lumen , $BIN_DST/lumen-qt6"
    say "Picker app:   $APP_DST  +  lumen.desktop / lumen.svg"
    say "SDDM config:  $SDDM_CONF  (Current=lumen)"
    say "Backup dir:   $newbackup"
    say "Login manager: NOT changed unless you explicitly agree in step 2."
    if ! confirm "Install Lumen now?"; then say "Nothing installed."; exit 0; fi

    step "Backing up existing files"
    asroot mkdir -p "$newbackup"
    for p in "$THEME_DST" "$APP_DST" "$BIN_DST/lumen" "$BIN_DST/lumen-qt6" \
             "/etc/sddm.conf" "$SDDM_CONF" \
             /usr/local/share/applications/lumen.desktop \
             /usr/local/share/icons/hicolor/scalable/apps/lumen.svg; do
        if [ -e "$p" ] && [ "$DRY" = 0 ]; then
            say "backup $p"
            asroot cp -a "$p" "$newbackup/$(echo "$p" | tr '/' '_')"
            printf '%s\t%s\n' "$(echo "$p" | tr '/' '_')" "$p" | asroot tee -a "$manifest" >/dev/null
        elif [ -e "$p" ]; then
            say "[dry-run] backup $p"
        fi
    done
    if [ -f "$THEME_DST/theme.conf.user" ] && [ "$DRY" = 0 ]; then
        conf_user="$(cat "$THEME_DST/theme.conf.user")"
    fi

    # Rollback removes only paths this installer created and restores any backups.
    rollback() {
        warn "Installation failed — rolling back changes."
        [ "$DRY" = 1 ] && return 0
        [ -n "$XVFB_PID" ] && kill "$XVFB_PID" 2>/dev/null || true
        if [ -f "$DM_FILE" ]; then
            local prev; prev="$(tr -d '[:space:]' < "$DM_FILE")"
            [ -n "$prev" ] && $SUDO systemctl enable "$prev.service" || true
            $SUDO systemctl disable sddm.service || true
            $SUDO rm -f "$DM_FILE"
        fi
        for p in "${created[@]}"; do $SUDO rm -rf "$p" || true; done
        if [ -f "$manifest" ]; then
            while IFS=$'\t' read -r name orig; do
                [ -n "$orig" ] || continue
                $SUDO rm -rf "$orig" || true
                $SUDO cp -a "$newbackup/$name" "$orig" || true
            done < "$manifest"
        fi
        warn "Your active login session was never stopped or restarted."
        warn "Backups are in $newbackup ; run lumen doctor to inspect."
    }
    trap 'rollback' ERR

    install_deps "$os"
    check_sddm_qt6

    step "Building and installing the Qt 6 runner"
    if [ "$DRY" = 0 ]; then
        local BUILD; BUILD="$(mktemp -d)"
        cmake -S "$ROOT/tools/qt" -B "$BUILD" >/dev/null
        cmake --build "$BUILD" -j2 >/dev/null
        asroot install -m 0755 "$BUILD/lumen-qt6" "$BIN_DST/lumen-qt6"
        rm -r "$BUILD"
    else
        say "[dry-run] cmake -S tools/qt -B <tmp> && cmake --build <tmp>"
        say "[dry-run] install -m 0755 lumen-qt6 $BIN_DST/lumen-qt6"
    fi
    created+=("$BIN_DST/lumen-qt6")

    step "Installing the SDDM theme (39 designs)"
    if [ "$DRY" = 0 ]; then
        asroot rm -rf "$THEME_DST"
        asroot mkdir -p "$THEME_DST"
        asroot cp -a "$ROOT/sddm/lumen/." "$THEME_DST/"
        # Replace the development symlink with real files for system use.
        if [ -L "$THEME_DST/themes" ]; then asroot rm -f "$THEME_DST/themes"; fi
        asroot mkdir -p "$THEME_DST/themes"
        asroot cp -a "$ROOT/themes/." "$THEME_DST/themes/"
        asroot chown -R root:root "$THEME_DST"
        asroot chmod -R a+rX "$THEME_DST"
        if [ -n "$conf_user" ]; then
            printf '%s\n' "$conf_user" | asroot tee "$THEME_DST/theme.conf.user" >/dev/null
        fi
    else
        say "[dry-run] copy sddm/lumen + themes (no symlinks) -> $THEME_DST"
    fi
    created+=("$THEME_DST")

    step "Installing the lumen command, picker app, menu and icon"
    asroot mkdir -p "$BIN_DST" /usr/local/share/applications /usr/local/share/icons/hicolor/scalable/apps
    run $SUDO install -m 0755 "$ROOT/bin/lumen" "$BIN_DST/lumen"
    created+=("$BIN_DST/lumen")
    if [ "$DRY" = 0 ]; then
        asroot mkdir -p "$APP_DST"
        asroot install -m 0644 "$ROOT/tools/qt/main.qml" "$ROOT/tools/qt/Preview.qml" \
                               "$ROOT/LICENSE" "$ROOT/LICENSE-ARTWORK.md" "$ROOT/CREDITS.md" "$APP_DST/"
        asroot install -m 0755 "$ROOT/install.sh" "$APP_DST/install.sh"
        asroot chown -R root:root "$APP_DST"
    else
        say "[dry-run] install picker app + docs -> $APP_DST"
    fi
    created+=("$APP_DST")
    run $SUDO install -m 0644 "$ROOT/lumen.desktop" /usr/local/share/applications/lumen.desktop
    created+=("/usr/local/share/applications/lumen.desktop")
    run $SUDO install -m 0644 "$ROOT/lumen.svg" /usr/local/share/icons/hicolor/scalable/apps/lumen.svg
    created+=("/usr/local/share/icons/hicolor/scalable/apps/lumen.svg")
    if [ "$DRY" = 0 ]; then
        command -v update-desktop-database >/dev/null 2>&1 && asroot update-desktop-database /usr/local/share/applications || true
        command -v gtk-update-icon-cache >/dev/null 2>&1 && asroot gtk-update-icon-cache -f -t /usr/local/share/icons/hicolor || true
    fi

    step "Pointing SDDM at the Lumen theme"
    if [ "$DRY" = 0 ]; then
        asroot mkdir -p /etc/sddm.conf.d
        printf '[Theme]\nCurrent=lumen\n' | asroot tee "$SDDM_CONF" >/dev/null
    else
        say "[dry-run] write $SDDM_CONF"
    fi
    created+=("$SDDM_CONF")

    step "Headless test preview (virtual display only, real screen untouched)"
    if [ "$DRY" = 0 ]; then
        local D=99
        while [ -e "/tmp/.X${D}-lock" ]; do D=$((D + 1)); done
        Xvfb ":$D" -screen 0 1280x720x24 -nolisten tcp >/dev/null 2>&1 &
        XVFB_PID=$!
        for _ in $(seq 1 30); do [ -S "/tmp/.X11-unix/X${D}" ] && break; sleep 0.1; done
        local SHOT PREVIEW_LOG
        SHOT="$(mktemp /tmp/lumen-preview-XXXXXX.png)"
        PREVIEW_LOG="$(mktemp /tmp/lumen-preview-XXXXXX.log)"
        if ! DISPLAY=":$D" QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=opengl LIBGL_ALWAYS_SOFTWARE=1 \
            "$BIN_DST/lumen-qt6" --mode preview --root "$THEME_DST" \
            --out "$SHOT" --verify --wait 500 --width 480 --height 270 >"$PREVIEW_LOG" 2>&1; then
            tail -12 "$PREVIEW_LOG" >&2
            rm -f "$SHOT" "$PREVIEW_LOG"
            die "Headless preview failed"
        fi
        grep -E 'distinct sampled colors' "$PREVIEW_LOG" | sed 's/^/  /'
        rm -f "$SHOT" "$PREVIEW_LOG"
        kill "$XVFB_PID" 2>/dev/null || true
        XVFB_PID=""
    else
        say "[dry-run] render one design on Xvfb and verify it is not blank"
    fi

    step "Switch login manager at next boot? (optional)"
    say "Active login manager: ${old:-none}"
    if [ "$old" = "sddm" ]; then
        say "SDDM is already active; no switch needed."
    elif [ "$SWITCH" = 1 ]; then
        say "--switch given: switching login manager at next boot."
    elif [ "$YES" = 0 ] && confirm "Switch from '${old:-none}' to SDDM at the next boot? (current session stays running)"; then
        say "Enabling sddm.service and disabling ${old:-old}.service (no service is stopped or restarted)."
        if [ "$DRY" = 0 ]; then
            $SUDO systemctl enable sddm.service
            [ -n "$old" ] && $SUDO systemctl disable "$old.service"
            printf '%s\n' "$old" | asroot tee "$DM_FILE" >/dev/null
        else
            say "[dry-run] systemctl enable sddm.service ; systemctl disable ${old}.service"
        fi
    else
        say "Kept '${old:-none}' untouched. SDDM is installed and ready whenever you choose to switch."
    fi

    trap - ERR
    step "Done"
    say "Run: lumen list | lumen set <id> | lumen test <id> | lumen doctor"
    say "Your current session was not interrupted; changes apply at the next login."
    say "If login ever fails: press Ctrl+Alt+F3, log in, and run: sudo systemctl disable sddm.service && sudo systemctl enable ${old:-your-old-dm}.service"
    say "Please take a Timeshift snapshot now."
}

if [ "$UNINSTALL" = 1 ]; then do_uninstall; else do_install; fi
