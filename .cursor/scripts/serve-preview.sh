#!/usr/bin/env bash
#
# Build the HTML preview from README.md and serve it over HTTP.
# Rebuilds on start so the preview always reflects the current README.
#
# Usage: .cursor/scripts/serve-preview.sh [PORT]   (default 8000)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

PORT="${1:-8000}"

echo "==> Building preview"
python3 .cursor/scripts/build-preview.py

echo "==> Serving preview at http://localhost:${PORT}/ (Ctrl+C to stop)"
exec python3 -m http.server "$PORT" --directory .cursor/build
