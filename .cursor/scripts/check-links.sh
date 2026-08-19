#!/usr/bin/env bash
#
# Broken-link checker for README.md.
#
# This is the maintenance workflow documented in .github/CONTRIBUTING.md,
# hardened for automated use: it follows redirects, sets a timeout and a
# User-Agent, and prints a summary. Any link returning a final status other
# than 2xx/3xx is reported.
#
# Usage:
#   .cursor/scripts/check-links.sh [LIMIT]
#     LIMIT  number of links to check (default 25), or "all" for every link.
#
# The full README contains ~900 external links; checking them all issues ~900
# network requests, so the default samples the first LIMIT links.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

LIMIT="${1:-25}"
TIMEOUT=15
UA="Mozilla/5.0 (compatible; tbosk-link-checker/1.0)"

mapfile -t LINKS < <(sed -n 's/.*href="\(http[^"]*\).*/\1/p' README.md)

if [[ "$LIMIT" != "all" ]]; then
  LINKS=("${LINKS[@]:0:$LIMIT}")
fi

total=${#LINKS[@]}
ok=0
broken=0
broken_list=()

echo "==> Checking $total link(s) in README.md (timeout ${TIMEOUT}s each)"
for url in "${LINKS[@]}"; do
  code=$(curl -s -L -A "$UA" --max-time "$TIMEOUT" -o /dev/null -w "%{http_code}" "$url" || echo "000")
  if [[ "$code" == 2* || "$code" == 3* ]]; then
    ok=$((ok + 1))
  else
    broken=$((broken + 1))
    broken_list+=("$code  $url")
  fi
done

echo "==> Summary: $ok reachable, $broken not reachable (of $total checked)"
if [[ $broken -gt 0 ]]; then
  echo "==> Not reachable (HTTP status  URL):"
  printf '  %s\n' "${broken_list[@]}"
fi
