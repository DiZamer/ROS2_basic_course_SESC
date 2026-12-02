#!/usr/bin/env bash
# Start virtual displays for headless GUI access via VNC/noVNC.
# Allows GUI applications (RViz2, Gazebo, etc.) to render without a physical X11 display.
#
# A lock file prevents two concurrent instances from killing each other's display.
# Idempotent: stale Xvfb/x11vnc/websockify/fluxbox for the requested displays
# are stopped first, so re-running the script does not pile up duplicate processes.
#
# Usage:
#   start_gui.sh                    — one display (:99, VNC 5900, Web 6080)
#   start_gui.sh --displays N       — N displays (:99.., VNC 5900.., Web 6080..)

set -u

# Parse arguments
NUM_DISPLAYS=1
while [ $# -gt 0 ]; do
    case "$1" in
        --displays)
            NUM_DISPLAYS="${2:-}"
            shift 2
            ;;
        *)
            echo "Usage: $0 [--displays N]"
            exit 1
            ;;
    esac
done

# Validate
if ! [[ "$NUM_DISPLAYS" =~ ^[1-9][0-9]*$ ]]; then
    echo "Error: --displays must be a positive integer"
    exit 1
fi

# VS Code may export WAYLAND_DISPLAY for its own Wayland socket.
# start_gui.sh provides an X11 display, so hide Wayland from child processes.
unset WAYLAND_DISPLAY XDG_SESSION_TYPE

for cmd in Xvfb x11vnc websockify fluxbox xdpyinfo flock; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "Error: required command not found: $cmd" >&2
        exit 1
    fi
done

# Prevent two concurrent instances from killing each other's display.
LOCK_FILE="/tmp/start_gui.lock"
exec 9>"$LOCK_FILE"
if ! flock -n 9; then
    echo "Error: start_gui.sh is already running." >&2
    echo "Stop the existing GUI server first (Ctrl+C in its terminal)." >&2
    exit 1
fi

ALL_PIDS=""

ensure_x11_socket_dir() {
    mkdir -p /tmp/.X11-unix 2>/dev/null || true
    chmod 1777 /tmp/.X11-unix 2>/dev/null || true
    if [ ! -d /tmp/.X11-unix ]; then
        echo "Error: cannot create /tmp/.X11-unix" >&2
        exit 1
    fi
}

cleanup() {
    if [ -n "${ALL_PIDS:-}" ]; then
        kill $ALL_PIDS 2>/dev/null || true
    fi
    local i
    for i in $(seq 0 $((NUM_DISPLAYS - 1))); do
        rm -f "/tmp/.X$((99 + i))-lock" 2>/dev/null || true
    done
    wait 2>/dev/null || true
}

wait_for_display() {
    local dnum="$1"
    local _
    for _ in $(seq 1 50); do
        if xdpyinfo -display ":$dnum" >/dev/null 2>&1; then
            return 0
        fi
        sleep 0.2
    done
    return 1
}

wait_for_port() {
    local port="$1"
    local pid="${2:-}"
    local _
    for _ in $(seq 1 150); do
        if command -v netstat >/dev/null 2>&1; then
            netstat -ltn 2>/dev/null | grep -q ":$port " && return 0
        else
            (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && return 0
        fi
        if [ -n "$pid" ] && ! kill -0 "$pid" 2>/dev/null; then
            return 1
        fi
        sleep 0.2
    done
    return 1
}

# Create fluxbox config once (shared by all displays)
setup_fluxbox_config() {
    mkdir -p ~/.fluxbox
    cat > ~/.fluxbox/menu << 'FBMENU'
[begin] (ROS2)
  [exec] (Terminal) { xterm }
  [exec] (RViz2) { rviz2 }
  [exec] (Gazebo) { gzclient }
  [exec] (FreeCAD) { freecad }
  [separator]
  [exec] (Reload config) { fluxbox-remote reconfigure }
  [exec] (Restart fluxbox) { fluxbox-remote restart }
  [exec] (Exit) { fluxbox-remote exit }
[end]
FBMENU
    if ! grep -q "toolbar.onTop" ~/.fluxbox/init 2>/dev/null; then
        echo "session.screen0.toolbar.onTop: false" >> ~/.fluxbox/init
        echo "session.screen0.toolbar.visible: true" >> ~/.fluxbox/init
    fi
}

# Stop any previous instance for the requested displays
stop_display() {
    local i="$1"
    local dnum="$((99 + i))"
    local vnc_port="$((5900 + i))"
    local web_port="$((6080 + i))"
    pkill -f "websockify --web /usr/share/novnc ${web_port} " 2>/dev/null
    pkill -f "x11vnc -display :${dnum}" 2>/dev/null
    pkill -f "Xvfb :${dnum} " 2>/dev/null
    rm -f "/tmp/.X${dnum}-lock" 2>/dev/null || true
}

echo "Stopping previous GUI server (displays: $NUM_DISPLAYS) ..."
for i in $(seq 0 $((NUM_DISPLAYS - 1))); do
    stop_display "$i"
done
pkill -x fluxbox 2>/dev/null
sleep 1

ensure_x11_socket_dir
setup_fluxbox_config
trap cleanup INT TERM

start_display() {
    local i="$1"
    local dnum="$((99 + i))"
    local vnc_port="$((5900 + i))"
    local web_port="$((6080 + i))"
    local vnc_pid web_pid

    # ── Xvfb ──
    echo "[$i] Starting Xvfb on display :$dnum ..."
    mkdir -p "/tmp/xvfb-$dnum"
    Xvfb ":$dnum" -screen 0 1920x1080x24 -nolisten tcp \
        -fbdir "/tmp/xvfb-$dnum" >"/tmp/xvfb-$dnum.log" 2>&1 &
    ALL_PIDS="$ALL_PIDS $!"

    if ! wait_for_display "$dnum"; then
        echo "Error: Xvfb failed on display :$dnum" >&2
        sed -n '1,80p' "/tmp/xvfb-$dnum.log" >&2 || true
        cleanup
        exit 1
    fi

    # ── x11vnc (-shared: allow several viewers / clean reconnect) ──
    echo "[$i] Starting x11vnc on port $vnc_port ..."
    x11vnc -display ":$dnum" -forever -shared -nopw \
        -rfbport "$vnc_port" >"/tmp/x11vnc-$dnum.log" 2>&1 &
    vnc_pid=$!
    ALL_PIDS="$ALL_PIDS $vnc_pid"

    if ! wait_for_port "$vnc_port" "$vnc_pid"; then
        echo "Error: x11vnc failed on port $vnc_port" >&2
        sed -n '1,80p' "/tmp/x11vnc-$dnum.log" >&2 || true
        cleanup
        exit 1
    fi

    # ── noVNC web proxy ──
    echo "[$i] Starting noVNC on port $web_port (http://localhost:$web_port) ..."
    websockify --web /usr/share/novnc "$web_port" localhost:"$vnc_port" \
        >"/tmp/websockify-$dnum.log" 2>&1 &
    web_pid=$!
    ALL_PIDS="$ALL_PIDS $web_pid"

    if ! wait_for_port "$web_port" "$web_pid"; then
        echo "Error: noVNC failed on port $web_port" >&2
        sed -n '1,80p' "/tmp/websockify-$dnum.log" >&2 || true
        cleanup
        exit 1
    fi

    # ── fluxbox window manager ──
    DISPLAY=":$dnum" fluxbox >"/tmp/fluxbox-$dnum.log" 2>&1 &
    ALL_PIDS="$ALL_PIDS $!"
}

# Start all displays
for i in $(seq 0 $((NUM_DISPLAYS - 1))); do
    start_display "$i"
done

echo ""
echo "GUI server ready — $NUM_DISPLAYS display(s)"
for i in $(seq 0 $((NUM_DISPLAYS - 1))); do
    echo "  [$i] DISPLAY=:$((99 + i))  Web: http://localhost:$((6080 + i))"
done
echo ""
echo "Open the Web URL above (auto-connect, auto-scaling)."
echo "Press Ctrl+C to stop all"

# Wait for any process to exit
wait
