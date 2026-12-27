#!/bin/bash
# Test Lumen's installer and CLI inside an isolated systemd-nspawn container
# built from an official distro OCI image. Never touches the host's login manager,
# partitions, fstab, GRUB, EFI, firmware or /etc/sudoers.
#
# Requires: sudo, docker, systemd-nspawn (all from official distro repos).
# Usage: sudo -n ./tools/sandbox_test.sh <arch|debian|ubuntu|kali|fedora|suse>
set -euo pipefail

ROOT="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"
BASE=/tmp; [ -d /tmp/opencode ] && BASE=/tmp/opencode
WORK="$(mktemp -d "${TMPDIR:-$BASE}/lumen-sandbox-XXXXXX")"
ROOTFS="$WORK/rootfs"
STUB="$WORK/systemd-system"
MACHINE="lumen-test-$$"
SUDO="sudo -n"

cleanup() {
    $SUDO docker rm -f "lumen-sb-$MACHINE" >/dev/null 2>&1 || true
    $SUDO rm -rf "$WORK" >/dev/null 2>&1 || true
}
trap cleanup EXIT

usage() {
    cat <<'EOF'
Test Lumen in an isolated distro sandbox (official OCI images only).

Usage: ./tools/sandbox_test.sh <distro>

Distros: arch, debian, ubuntu, kali, fedora, suse
Needs:   sudo, docker, systemd-nspawn (official packages).
Note:    Ubuntu 24.04's official SDDM 0.20 is Qt 5 only; the installer
         stops there with a clear message (Lumen requires SDDM 0.21+/Qt 6).
EOF
    exit 0
}

case "${1:-}" in
    -h|--help|"") usage ;;
    arch)   IMG=archlinux:latest ;;
    debian) IMG=debian:trixie ;;
    ubuntu) IMG=ubuntu:24.04 ;;
    kali)   IMG=kalilinux/kali-rolling ;;
    fedora) IMG=fedora:42 ;;
    suse)   IMG=opensuse/tumbleweed ;;
    *) echo "sandbox_test: unknown distro: $1" >&2; usage ;;
esac
DISTRO="$1"

if ! $SUDO true 2>/dev/null; then
    echo "This script needs passwordless sudo (sudo -n true). Run with sudo or ask your admin." >&2
    exit 1
fi
for c in docker systemd-nspawn; do
    command -v "$c" >/dev/null || { echo "Missing $c (install from your distro's official repos)." >&2; exit 1; }
done

echo "== Pulling official image: $IMG =="
$SUDO docker pull "$IMG" >/dev/null
mkdir -p "$ROOTFS" "$STUB"
$SUDO docker create --name "lumen-sb-$MACHINE" "$IMG" >/dev/null
$SUDO docker export "lumen-sb-$MACHINE" | $SUDO tar -x -C "$ROOTFS"
$SUDO docker rm "lumen-sb-$MACHINE" >/dev/null

# Prepare container-only sandbox details (never host settings).
$SUDO rm -f "$ROOTFS/etc/resolv.conf"
$SUDO cp /etc/resolv.conf "$ROOTFS/etc/resolv.conf"
$SUDO chown -R root:root "$ROOTFS"
case "$DISTRO" in
    arch)
        $SUDO systemd-nspawn -D "$ROOTFS" --machine="prep-$MACHINE" \
            /bin/bash -lc 'pacman -Sy --noconfirm >/dev/null' ;;
    suse)
        # Tumbleweed container images ship busybox-diffutils, which conflicts with
        # diffutils pulled in by qt6-base-devel on a normal desktop install.
        $SUDO systemd-nspawn -D "$ROOTFS" --machine="prep-$MACHINE" \
            /bin/bash -lc 'zypper --non-interactive remove busybox-diffutils >/dev/null 2>&1; zypper --non-interactive install diffutils >/dev/null 2>&1' ;;
esac

echo "== Running installer and CLI checks in $DISTRO sandbox =="
$SUDO systemd-nspawn -D "$ROOTFS" --machine="$MACHINE" \
    --bind-ro="$ROOT:/src/lumen" --bind-ro="$STUB:/run/systemd/system" \
    /bin/bash -lc '
    set -e
    . /etc/os-release; echo "OS: $PRETTY_NAME"
    cd /src/lumen && ./install.sh --yes
    lumen doctor | grep -E "Current design|Catalog|Compiled shaders|Videos|Qt6 runner"
    lumen list | tail -1
    lumen set koi
    lumen get
    lumen undo
    lumen get
    Xvfb :77 -screen 0 640x360x24 -nolisten tcp >/dev/null 2>&1 &
    XPID=$!; sleep 1
    DISPLAY=:77 QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=opengl LIBGL_ALWAYS_SOFTWARE=1 \
        /usr/local/bin/lumen-qt6 --mode preview --root /usr/share/sddm/themes/lumen \
        --out /tmp/lumen-check.png --verify --wait 400 --width 320 --height 180 2>&1 | grep "distinct sampled colors"
    kill "$XPID" 2>/dev/null || true
    echo "SANDBOX_OK"
'
