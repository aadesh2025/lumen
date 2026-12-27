#!/bin/bash
# Install, use and remove Lumen inside a THROWAWAY container (used by GitHub's checks).
# It changes the system it runs on, so never run it on your own computer.
set -euo pipefail
if [ "${GITHUB_ACTIONS:-}" != true ]; then
    echo "Refusing to run: this is only for GitHub's throwaway containers." >&2
    exit 1
fi
cd "$(dirname "$(readlink -f "$0")")/.."
mkdir -p /run/systemd/system          # containers have no running systemd
export SYSTEMD_OFFLINE=1
./install.sh --yes
lumen doctor
lumen set koi
[ "$(lumen get)" = koi ]
lumen undo
[ "$(lumen get)" = star ]
/usr/local/share/lumen/install.sh --uninstall --yes
[ ! -e /usr/share/sddm/themes/lumen ] && [ ! -e /usr/local/bin/lumen ]
echo "Install, set, undo and uninstall all passed."
