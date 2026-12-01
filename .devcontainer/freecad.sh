#!/usr/bin/env bash
# Launch FreeCAD inside the Dev Container.
# Uses the pre-extracted /opt/freecad when present, otherwise a workspace AppImage.
# Adds ROS Python paths for RobotCAD ros2_controllers support.

set +u

if [ -f "/opt/ros/${ROS_DISTRO:-jazzy}/setup.bash" ]; then
    # shellcheck disable=SC1090
    source "/opt/ros/${ROS_DISTRO:-jazzy}/setup.bash"
fi

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/runtime-$(id -u)}"
mkdir -p "$XDG_RUNTIME_DIR"
chmod 700 "$XDG_RUNTIME_DIR" 2>/dev/null || true

case "${1:-}" in
    --version|-v)
        if [ -x /opt/freecad/usr/bin/freecadcmd ]; then
            exec /opt/freecad/usr/bin/freecadcmd --version
        fi
        ;;
    --help|-h)
        if [ -x /opt/freecad/AppRun ]; then
            exec /opt/freecad/AppRun "$@"
        fi
        ;;
esac

module_args=()
if [ -n "${PYTHONPATH:-}" ]; then
    IFS=':' read -r -a py_paths <<< "$PYTHONPATH"
    for path in "${py_paths[@]}"; do
        [ -n "$path" ] && module_args+=(--module-path "$path")
    done
fi

if [ -x /opt/freecad/AppRun ]; then
    exec /opt/freecad/AppRun "${module_args[@]}" "$@"
fi

appimage=""
for candidate in /workspaces/*/FreeCAD*.AppImage; do
    if [ -f "$candidate" ]; then
        appimage="$candidate"
        break
    fi
done

if [ -z "$appimage" ]; then
    echo "FreeCAD not found." >&2
    echo "Expected /opt/freecad/AppRun or /workspaces/*/FreeCAD*.AppImage." >&2
    exit 1
fi

if [ ! -x "$appimage" ]; then
    chmod +x "$appimage" 2>/dev/null || true
fi

exec "$appimage" --appimage-extract-and-run "${module_args[@]}" "$@"
