#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Test: test-security-hygiene.sh
# Purpose: Ensure no proprietary binary images, firmware files, GPG keys, private keys,
#          access tokens, or hardcoded credentials exist in the Git repository.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== [TEST] Security Hygiene, Restricted Artifacts & Secret Scan ==="

FAILURES=0

# 1. Check for forbidden binary/proprietary/key file extensions
FORBIDDEN_FILES="$(find "${REPO_ROOT}" -path "${REPO_ROOT}/.git" -prune -o \
  -type f \( \
    -iname '*.iso' -o -iname '*.img' -o -iname '*.qcow2' -o -iname '*.deb' \
    -o -iname '*.cab' -o -iname '*.cap' -o -iname '*.gpg' -o -iname '*.key' \
    -o -iname '*.pem' -o -iname '*.p12' -o -iname '*.pfx' -o -iname '*.tar.gz' \
    -o -iname '*.tgz' -o -iname '*.bin' \
  \) -print)"

if [[ -n "${FORBIDDEN_FILES}" ]]; then
  echo "FAIL: Forbidden binary/key/proprietary file(s) found in repository:" >&2
  printf '%s\n' "${FORBIDDEN_FILES}" >&2
  FAILURES=$((FAILURES + 1))
fi

# 2. Scan tracked/workspace text files for common secret patterns (private keys, tokens)
SECRET_PATTERNS=(
  '-----BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY-----'
  'ghp_[A-Za-z0-9]{36}'
  'github_pat_[A-Za-z0-9_]{20,}'
  'AKIA[0-9A-Z]{16}'
  'nvapi-[A-Za-z0-9_-]{20,}'
)

for pat in "${SECRET_PATTERNS[@]}"; do
  matches="$(grep -rnE --exclude-dir=.git --exclude='test-security-hygiene.sh' -e "${pat}" "${REPO_ROOT}" || true)"
  if [[ -n "${matches}" ]]; then
    echo "FAIL: Potential secret matching pattern '${pat}':" >&2
    printf '%s\n' "${matches}" >&2
    FAILURES=$((FAILURES + 1))
  fi
done

# 3. Ensure no large files (> 5 MiB) are committed
LARGE_FILES="$(find "${REPO_ROOT}" -path "${REPO_ROOT}/.git" -prune -o -type f -size +5M -print)"
if [[ -n "${LARGE_FILES}" ]]; then
  echo "FAIL: File(s) exceeding 5 MiB found:" >&2
  printf '%s\n' "${LARGE_FILES}" >&2
  FAILURES=$((FAILURES + 1))
fi

if [[ ${FAILURES} -gt 0 ]]; then
  echo "FAIL: Security hygiene check found ${FAILURES} issue class(es)." >&2
  exit 1
fi

echo "PASS: No restricted binaries, keys, secrets, or oversized artifacts detected."
