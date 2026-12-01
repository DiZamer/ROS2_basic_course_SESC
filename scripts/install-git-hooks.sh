#!/usr/bin/env bash
# Install the repository Git hooks. Run once per clone.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

git config core.hooksPath .githooks
chmod +x .githooks/pre-push

echo "Git hooks installed: core.hooksPath=.githooks"
