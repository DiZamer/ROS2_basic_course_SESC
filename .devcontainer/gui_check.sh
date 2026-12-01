#!/usr/bin/env bash
# Check that the current DISPLAY can show GUI applications.
# Run inside the Dev Container after starting the display (VNC or host X11).

set -u

fail=0

echo "DISPLAY=${DISPLAY:-<unset>}"

if ! command -v xdpyinfo >/dev/null 2>&1; then
    echo "FAIL: xdpyinfo not found (install x11-utils)"
    exit 1
fi

if ! xdpyinfo >/dev/null 2>&1; then
    echo "FAIL: cannot connect to X display ${DISPLAY:-<unset>}"
    echo "VNC: run start_gui.sh and use DISPLAY=:99."
    echo "X11: grant access with 'xhost +local:' and check DISPLAY."
    exit 1
fi

echo "PASS: X display"
xdpyinfo | sed -n '1,3p'

if [ "${DISPLAY:-}" = ":99" ]; then
    echo ""
    if [ -S /tmp/.X11-unix/X99 ]; then
        echo "PASS: /tmp/.X11-unix/X99 exists"
    else
        echo "FAIL: /tmp/.X11-unix/X99 is missing"
        echo "Run start_gui.sh and check /tmp/xvfb-99.log."
        fail=1
    fi
fi

if command -v glxinfo >/dev/null 2>&1; then
    echo ""
    echo "OpenGL:"
    glxinfo -B 2>/dev/null | grep -E 'OpenGL renderer|OpenGL version|OpenGL vendor' || true
else
    echo "WARN: glxinfo not found (install mesa-utils)"
fi

echo ""
if ! command -v rviz2 >/dev/null 2>&1; then
    echo "FAIL: rviz2 not found"
    exit 1
fi

log_file="$(mktemp)"
rviz2 >"$log_file" 2>&1 &
rviz_pid=$!
found=0

for _ in $(seq 1 45); do
    if xwininfo -root -tree 2>/dev/null | grep -qi 'rviz'; then
        found=1
        break
    fi
    if ! kill -0 "$rviz_pid" 2>/dev/null; then
        break
    fi
    sleep 1
done

if [ "$found" -eq 1 ]; then
    echo "PASS: rviz2 window is visible"
else
    echo "FAIL: rviz2 window did not appear"
    sed -n '1,80p' "$log_file"
    fail=1
fi

kill "$rviz_pid" 2>/dev/null || true
wait "$rviz_pid" 2>/dev/null || true
rm -f "$log_file"

if [ "${DISPLAY:-}" = ":99" ]; then
    echo ""
    if command -v netstat >/dev/null 2>&1; then
        if netstat -ltn 2>/dev/null | grep -q ':5900 '; then
            echo "PASS: x11vnc is listening on port 5900"
        else
            echo "FAIL: x11vnc is not listening on port 5900"
            echo "Check /tmp/x11vnc-99.log and restart start_gui.sh."
            fail=1
        fi
    fi

    if command -v curl >/dev/null 2>&1 && curl -fsS http://localhost:6080/ >/dev/null 2>&1; then
        echo "PASS: noVNC http://localhost:6080"
    else
        echo "FAIL: noVNC is not responding on http://localhost:6080"
        echo "Run start_gui.sh in another terminal."
        fail=1
    fi
fi

if [ "$fail" -ne 0 ]; then
    echo ""
    echo "GUI check failed."
    exit 1
fi

echo ""
echo "GUI check passed."
