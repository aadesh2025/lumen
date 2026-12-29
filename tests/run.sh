#!/bin/bash
# All tests that need no root and touch nothing outside temporary folders.
# The login and design tests use a stand-in SDDM: they do not test real authentication.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."

RUNNER="${QMLTESTRUNNER:-$(command -v qmltestrunner6 || ls /usr/lib/qt6/bin/qmltestrunner /usr/lib64/qt6/bin/qmltestrunner 2>/dev/null | head -1)}"
[ -x "$RUNNER" ] || { echo "qmltestrunner (Qt 6) not found" >&2; exit 2; }

fail=0
echo "== Command line"
python3 -B tests/test_cli.py || fail=1

D=99
while [ -e "/tmp/.X${D}-lock" ]; do D=$((D + 1)); done
Xvfb ":$D" -screen 0 1280x720x24 -nolisten tcp >/dev/null 2>&1 &
XPID=$!
LOG="$(mktemp)"
trap 'kill "$XPID" 2>/dev/null; rm -f "$LOG"' EXIT
for _ in $(seq 1 50); do [ -S "/tmp/.X11-unix/X$D" ] && break; sleep 0.1; done

for t in tests/tst_login.qml tests/tst_designs.qml; do
    echo "== $t (mock SDDM)"
    DISPLAY=":$D" QT_QPA_PLATFORM=xcb QT_QUICK_BACKEND=opengl LIBGL_ALWAYS_SOFTWARE=1 \
        QT_FORCE_STDERR_LOGGING=1 timeout 600 "$RUNNER" -input "$t" >"$LOG" 2>&1 || fail=1
    grep -E '^(FAIL|XFAIL|XPASS|Totals)|^ +(Actual|Expected|Loc)' "$LOG" || { tail -20 "$LOG"; fail=1; }
    # A screen that passes its checks but prints errors is still broken.
    if grep -E 'QWARN|TypeError|ReferenceError|Failed to deserialize|video:' "$LOG" | head -15 | grep .; then fail=1; fi
done

[ "$fail" = 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
exit "$fail"
