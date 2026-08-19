#!/usr/bin/env bash
#
# Idempotent dependency setup for the-book-of-secret-knowledge Cloud Agent
# environment. This repository is a documentation project (a large Markdown
# "book"), so the development toolchain is:
#   * markdownlint-cli  - lint the Markdown/HTML in README.md
#   * python-markdown   - render README.md to a browsable HTML preview
#
# Safe to run repeatedly: package managers no-op when everything is present.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

echo "==> Installing Markdown linter (markdownlint-cli) into .cursor/tools"
npm install --prefix .cursor/tools --no-audit --no-fund --silent

echo "==> Installing Markdown renderer (python-markdown + pygments)"
python3 -m pip install --user --break-system-packages --quiet \
  markdown pymdown-extensions pygments

echo "==> Tool versions"
.cursor/tools/node_modules/.bin/markdownlint --version
python3 -c "import markdown, pygments; print('python-markdown', markdown.__version__, '| pygments', pygments.__version__)"

echo "==> install.sh complete"
