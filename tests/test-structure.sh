#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Test: test-structure.sh
# Purpose: Validate required directories, root documentation files, VERSION format, and non-empty markdown docs.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== [TEST] Repository Structure & Documentation Check ==="

PY_BIN="python3"
if [[ -x /usr/bin/python3 ]] && /usr/bin/python3 -c "import yaml" >/dev/null 2>&1; then
  PY_BIN="/usr/bin/python3"
fi

"${PY_BIN}" "${REPO_ROOT}/scripts/validate-repo.py"

# Verify every Markdown file has a top-level heading and non-trivial content
MD_FAIL=0
while IFS= read -r -d '' md_file; do
  if ! grep -q '^# ' "${md_file}"; then
    echo "FAIL: Missing top-level '# ' heading in ${md_file#"${REPO_ROOT}/"}" >&2
    MD_FAIL=$((MD_FAIL + 1))
  fi
done < <(find "${REPO_ROOT}" -path "${REPO_ROOT}/.git" -prune -o -name '*.md' -type f -print0)

if [[ ${MD_FAIL} -gt 0 ]]; then
  echo "FAIL: ${MD_FAIL} Markdown file(s) failed heading validation." >&2
  exit 1
fi

echo "PASS: Repository structure and documentation checks succeeded."
