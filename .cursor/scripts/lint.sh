#!/usr/bin/env bash
#
# Lint the repository's Markdown with a config tuned for this HTML-rich
# awesome-list (see .cursor/markdownlint.json). Rules that fight the book's
# intentional format (inline HTML, long link lines, custom horizontal rules,
# repeated TOC back-link headings) are disabled; structural rules stay on.
#
# Usage: .cursor/scripts/lint.sh [markdown files...]   (defaults to README.md)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

MARKDOWNLINT=".cursor/tools/node_modules/.bin/markdownlint"
if [[ ! -x "$MARKDOWNLINT" ]]; then
  echo "markdownlint not found; run .cursor/scripts/install.sh first" >&2
  exit 1
fi

TARGETS=("$@")
if [[ ${#TARGETS[@]} -eq 0 ]]; then
  TARGETS=("README.md")
fi

echo "==> Linting: ${TARGETS[*]}"
"$MARKDOWNLINT" --config .cursor/markdownlint.json "${TARGETS[@]}"
echo "==> Lint finished with no blocking errors"
