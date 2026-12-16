#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Test Runner: run-all.sh
# Purpose: Execute all lightweight, non-destructive repository validation tests.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "${SCRIPT_DIR}/test-structure.sh"
bash "${SCRIPT_DIR}/test-scripts.sh"
python3 "${SCRIPT_DIR}/test-manifests.py"
bash "${SCRIPT_DIR}/test-security-hygiene.sh"

echo ""
echo "=========================================================="
echo "ALL DAYSTROM OS BASELINE VALIDATION TESTS PASSED."
echo "=========================================================="
