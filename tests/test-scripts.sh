#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Test: test-scripts.sh
# Purpose: Run bash -n syntax validation, ShellCheck static analysis, and safe --help / --dry-run smoke tests.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

echo "=== [TEST] Shell Script Syntax, ShellCheck & Dry-Run Validation ==="

mapfile -t SH_FILES < <(find "${REPO_ROOT}/scripts" "${REPO_ROOT}/benchmarks" "${REPO_ROOT}/tests" -maxdepth 2 -type f -name '*.sh' | sort)

if [[ ${#SH_FILES[@]} -eq 0 ]]; then
  echo "FAIL: No shell scripts found." >&2
  exit 1
fi

for f in "${SH_FILES[@]}"; do
  bash -n "${f}"
  echo "  bash -n OK: ${f#"${REPO_ROOT}/"}"
done

if command -v shellcheck >/dev/null 2>&1; then
  shellcheck --severity=warning "${SH_FILES[@]}"
  echo "  shellcheck OK (${#SH_FILES[@]} scripts)"
else
  echo "WARN: shellcheck not installed; skipped static lint." >&2
fi

# Safe read-only / dry-run smoke checks
bash "${REPO_ROOT}/scripts/check-prerequisites.sh" --json | jq -e '.architecture and .os_id' >/dev/null
bash "${REPO_ROOT}/scripts/fetch-upstream-metadata.sh" --dry-run >/dev/null
bash "${REPO_ROOT}/scripts/setup-ubuntu-reference.sh" --dry-run >/dev/null
bash "${REPO_ROOT}/scripts/prepare-nvidia-provisioning.sh" --target dgx-spark --dry-run >/dev/null
bash "${REPO_ROOT}/scripts/prepare-nvidia-provisioning.sh" --target dgx-station --dry-run >/dev/null
bash "${REPO_ROOT}/scripts/generate-inventory.sh" --dry-run >/dev/null
bash "${REPO_ROOT}/scripts/verify-checksums.sh" --help >/dev/null
bash "${REPO_ROOT}/benchmarks/run-cpu-os-baseline.sh" --dry-run >/dev/null

# Verify checksum verification script against a deterministic temporary test fixture
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT
printf 'daystrom-baseline-checksum-fixture\n' > "${TMP_DIR}/fixture.txt"
FIX_SHA="$(sha256sum "${TMP_DIR}/fixture.txt" | awk '{print $1}')"
bash "${REPO_ROOT}/scripts/verify-checksums.sh" --file "${TMP_DIR}/fixture.txt" --sha256 "${FIX_SHA}" >/dev/null

# Verify non-destructive inventory and benchmark snapshot generation
bash "${REPO_ROOT}/benchmarks/run-cpu-os-baseline.sh" | jq -e '.schema_version == "1.0.0" and .metrics.gpu_utilization.status == "hardware_validation_pending"' >/dev/null

echo "PASS: All shell scripts passed syntax, ShellCheck, and dry-run smoke checks."
