#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: verify-checksums.sh
# Purpose: Verify SHA-256 checksums of locally downloaded upstream files against a SHA256SUMS file
#          or against checksums recorded in manifests/*.json, and optionally verify detached GPG signatures.
# Safety: Read-only verification; makes no modifications.

set -euo pipefail

FILE_PATH=""
EXPECTED_SHA256=""
SUMS_FILE=""
SIG_FILE=""
KEYRING=""

usage() {
  cat <<'EOF'
Usage:
  verify-checksums.sh --file PATH --sha256 EXPECTED_HEX
  verify-checksums.sh --sums SHA256SUMS --file PATH [--sig SHA256SUMS.gpg --keyring KEYRING]

Verifies cryptographic integrity of downloaded upstream artifacts.

Options:
  --file PATH        Path to the downloaded file to verify
  --sha256 HEX       Expected 64-character lowercase SHA-256 hex digest
  --sums PATH        Path to an official SHA256SUMS file
  --sig PATH         Optional detached GPG signature file (.gpg) for --sums
  --keyring PATH     Optional GPG keyring to verify --sig against
  -h, --help         Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --file) FILE_PATH="$2"; shift 2 ;;
    --sha256) EXPECTED_SHA256="$2"; shift 2 ;;
    --sums) SUMS_FILE="$2"; shift 2 ;;
    --sig) SIG_FILE="$2"; shift 2 ;;
    --keyring) KEYRING="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -z "${FILE_PATH}" ]]; then
  echo "ERROR: --file is required." >&2
  usage >&2
  exit 2
fi

if [[ ! -f "${FILE_PATH}" ]]; then
  echo "ERROR: File not found: ${FILE_PATH}" >&2
  exit 1
fi

if [[ -n "${SIG_FILE}" ]]; then
  if [[ -z "${SUMS_FILE}" ]]; then
    echo "ERROR: --sig requires --sums." >&2
    exit 2
  fi
  if ! command -v gpg >/dev/null 2>&1; then
    echo "ERROR: gpg is required for signature verification." >&2
    exit 1
  fi
  echo "Verifying GPG signature: ${SIG_FILE} -> ${SUMS_FILE}"
  if [[ -n "${KEYRING}" ]]; then
    gpg --no-default-keyring --keyring "${KEYRING}" --verify "${SIG_FILE}" "${SUMS_FILE}"
  else
    gpg --verify "${SIG_FILE}" "${SUMS_FILE}"
  fi
fi

ACTUAL_SHA256="$(sha256sum "${FILE_PATH}" | awk '{print $1}')"

if [[ -n "${SUMS_FILE}" ]]; then
  if [[ ! -f "${SUMS_FILE}" ]]; then
    echo "ERROR: SHA256SUMS file not found: ${SUMS_FILE}" >&2
    exit 1
  fi
  BASENAME="$(basename "${FILE_PATH}")"
  EXPECTED_SHA256="$(awk -v name="${BASENAME}" '$2 == name || $2 == "*"name {print $1; exit}' "${SUMS_FILE}")"
  if [[ -z "${EXPECTED_SHA256}" ]]; then
    echo "ERROR: Entry for '${BASENAME}' not found in ${SUMS_FILE}" >&2
    exit 1
  fi
fi

if [[ -z "${EXPECTED_SHA256}" ]]; then
  echo "ERROR: Provide either --sha256 or --sums." >&2
  exit 2
fi

if [[ "${ACTUAL_SHA256}" != "${EXPECTED_SHA256}" ]]; then
  echo "FAIL: SHA-256 mismatch for ${FILE_PATH}" >&2
  echo "  Expected: ${EXPECTED_SHA256}" >&2
  echo "  Actual:   ${ACTUAL_SHA256}" >&2
  exit 1
fi

echo "PASS: SHA-256 verified for ${FILE_PATH} (${ACTUAL_SHA256})"
