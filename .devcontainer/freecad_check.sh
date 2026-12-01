#!/usr/bin/env bash
# Check that FreeCAD and RobotCAD work with the current DISPLAY.

set +u

if [ -f "/opt/ros/${ROS_DISTRO:-jazzy}/setup.bash" ]; then
    # shellcheck disable=SC1090
    source "/opt/ros/${ROS_DISTRO:-jazzy}/setup.bash"
fi

fail=0

if ! command -v freecad >/dev/null 2>&1; then
    echo "FAIL: freecad not found"
    exit 1
fi

echo "FreeCAD version:"
if [ -x /opt/freecad/usr/bin/freecadcmd ]; then
    /opt/freecad/usr/bin/freecadcmd --version || fail=1
else
    freecad --version || fail=1
fi

addon="$HOME/.local/share/FreeCAD/Mod/freecad.robotcad"
if [ -d "$addon" ]; then
    echo "PASS: RobotCAD addon found: $addon"
else
    echo "WARN: RobotCAD addon not found: $addon"
fi

if [ -z "${DISPLAY:-}" ]; then
    echo "FAIL: DISPLAY is empty"
    exit 1
fi

if ! xdpyinfo >/dev/null 2>&1; then
    echo "FAIL: cannot open display ${DISPLAY}"
    exit 1
fi

if command -v freecadcmd >/dev/null 2>&1; then
    wb_log="$(mktemp)"
    if timeout 90 freecadcmd -c \
        "import FreeCADGui; FreeCADGui.showMainWindow(); print('WORKBENCHES=' + ','.join(sorted(FreeCADGui.listWorkbenches().keys())))" \
        >"$wb_log" 2>&1; then
        if grep -q 'CrossWorkbench' "$wb_log"; then
            echo "PASS: RobotCAD workbench loaded (CrossWorkbench)"
        else
            echo "WARN: RobotCAD workbench not found in loaded workbenches"
        fi
    else
        echo "WARN: could not query FreeCAD workbenches"
    fi
    rm -f "$wb_log"
fi

log_file="$(mktemp)"
freecad "$@" >"$log_file" 2>&1 &
freecad_pid=$!
found=0

for _ in $(seq 1 90); do
    if xwininfo -root -tree 2>/dev/null | grep -qi 'freecad'; then
        found=1
        break
    fi
    if ! kill -0 "$freecad_pid" 2>/dev/null; then
        break
    fi
    sleep 1
done

if [ "$found" -eq 1 ]; then
    echo "PASS: FreeCAD window is visible"
else
    echo "FAIL: FreeCAD window did not appear"
    sed -n '1,120p' "$log_file"
    fail=1
fi

kill "$freecad_pid" 2>/dev/null || true
wait "$freecad_pid" 2>/dev/null || true
rm -f "$log_file"

if [ "$fail" -ne 0 ]; then
    echo "FreeCAD check failed."
    exit 1
fi

echo "FreeCAD check passed."
