#!/usr/bin/env bash
# Switch the active Dev Container profile.
#
# students  - universal VNC/noVNC profile (default; works on Windows and Linux)
# teacher   - Ubuntu native X11 + NVIDIA dGPU profile
# windows   - Windows native X11 via VcXsrv profile
#
# Only .devcontainer/devcontainer.json and
# 3_Robot/TIAgo_humble/.devcontainer/devcontainer.json are changed.
# Run "Dev Containers: Rebuild Container" after switching.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

MAIN_PROFILES="$ROOT/.devcontainer/profiles"
TIA_PROFILES="$ROOT/3_Robot/TIAgo_humble/.devcontainer/profiles"
MAIN_ACTIVE="$ROOT/.devcontainer/devcontainer.json"
TIA_ACTIVE="$ROOT/3_Robot/TIAgo_humble/.devcontainer/devcontainer.json"

die() {
    echo "Error: $*" >&2
    exit 1
}

require_profiles() {
    local name="$1"
    [ -f "$MAIN_PROFILES/$name" ] || die "profile not found: $MAIN_PROFILES/$name"
    [ -f "$TIA_PROFILES/$name" ] || die "profile not found: $TIA_PROFILES/$name"
}

copy_profile() {
    local name="$1"
    require_profiles "$name"
    cp "$MAIN_PROFILES/$name" "$MAIN_ACTIVE"
    cp "$TIA_PROFILES/$name" "$TIA_ACTIVE"
    echo "Applied profile: $name"
    echo "  $MAIN_ACTIVE"
    echo "  $TIA_ACTIVE"
}

status_one() {
    local label="$1"
    local active="$2"
    local profiles="$3"
    local name state="custom"
    for name in students-vnc.json teacher-ubuntu-x11-gpu.json windows-x11.json; do
        if [ -f "$profiles/$name" ] && cmp -s "$active" "$profiles/$name"; then
            state="${name%.json}"
            break
        fi
    done
    printf '%-6s %s\n' "$label:" "$state"
}

status() {
    status_one main "$MAIN_ACTIVE" "$MAIN_PROFILES"
    status_one tiago "$TIA_ACTIVE" "$TIA_PROFILES"
}

check_students() {
    local rc=0
    if ! cmp -s "$MAIN_ACTIVE" "$MAIN_PROFILES/students-vnc.json"; then
        echo "main config is not students-vnc" >&2
        rc=1
    fi
    if ! cmp -s "$TIA_ACTIVE" "$TIA_PROFILES/students-vnc.json"; then
        echo "TIAgo config is not students-vnc" >&2
        rc=1
    fi
    return "$rc"
}

preflight_teacher() {
    [ -n "${DISPLAY:-}" ] || die "DISPLAY is empty. Native X11 needs a running X server."
    command -v nvidia-smi >/dev/null 2>&1 || die "nvidia-smi not found. Install the NVIDIA driver and nvidia-container-toolkit."
    if command -v docker >/dev/null 2>&1; then
        if ! docker info --format '{{json .Runtimes}}' 2>/dev/null | grep -q 'nvidia'; then
            echo "Warning: Docker does not report an nvidia runtime; '--gpus all' may fail." >&2
        fi
    fi
    if command -v xhost >/dev/null 2>&1; then
        xhost +local: >/dev/null 2>&1 || echo "Warning: 'xhost +local:' failed; grant X11 access manually." >&2
    else
        echo "Warning: xhost not found; grant X11 access manually." >&2
    fi
}

case "${1:-}" in
    students|universal)
        copy_profile students-vnc.json
        echo "Student/VNC config is active. Rebuild Container in VS Code."
        ;;
    teacher|gpu)
        preflight_teacher
        copy_profile teacher-ubuntu-x11-gpu.json
        echo "Teacher X11 + GPU config is active. Rebuild Container in VS Code."
        ;;
    windows|vcxsrv)
        copy_profile windows-x11.json
        echo "Windows VcXsrv config is active. Rebuild Container in VS Code."
        ;;
    status)
        status
        ;;
    check)
        if check_students; then
            echo "OK: student/VNC config is active."
        else
            echo "FAIL: run './scripts/devcontainer-mode.sh students' before commit/push." >&2
            exit 1
        fi
        ;;
    *)
        echo "Usage: $0 {students|teacher|windows|status|check}" >&2
        exit 1
        ;;
esac
