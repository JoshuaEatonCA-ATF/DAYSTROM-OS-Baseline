#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: generate-inventory.sh
# Purpose: Generate a machine-readable JSON inventory of the current Ubuntu/Linux host
#          (OS release, kernel, architecture, installed dpkg packages, and optional NVIDIA driver/GPU state).
# Safety: Read-only inspection; writes only to the specified output JSON path (or stdout).

set -euo pipefail

OUT_FILE=""
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: generate-inventory.sh [--output FILE] [--dry-run] [--help]

Generates a reproducible JSON package and platform inventory from the local host.

Options:
  --output FILE    Write inventory JSON to FILE (default: stdout)
  --dry-run        Describe actions without generating output file
  -h, --help       Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output) OUT_FILE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "${DRY_RUN}" == true ]]; then
  echo "[DRY-RUN] Would inspect /etc/os-release, uname, dpkg-query, and optional nvidia-smi."
  if [[ -n "${OUT_FILE}" ]]; then
    echo "[DRY-RUN] Would write JSON inventory to: ${OUT_FILE}"
  else
    echo "[DRY-RUN] Would emit JSON inventory to stdout."
  fi
  exit 0
fi

command -v jq >/dev/null 2>&1 || { echo "ERROR: jq is required." >&2; exit 1; }
command -v dpkg-query >/dev/null 2>&1 || { echo "ERROR: dpkg-query is required (Debian/Ubuntu host)." >&2; exit 1; }

TIMESTAMP="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
ARCH="$(dpkg --print-architecture)"
KERNEL="$(uname -r)"
PRETTY_OS="unknown"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  PRETTY_OS="${PRETTY_NAME:-unknown}"
fi

NVIDIA_DRIVER="null"
if command -v nvidia-smi >/dev/null 2>&1; then
  drv="$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null | head -n 1 || true)"
  if [[ -n "${drv}" ]]; then
    NVIDIA_DRIVER="$(jq -Rn --arg v "${drv}" '$v')"
  fi
fi

PKGS_JSON="$(dpkg-query -W -f='${Package}\t${Version}\t${Architecture}\n' | \
  jq -Rn '[inputs | split("\t") | select(length == 3) | {package: .[0], version: .[1], architecture: .[2]}]')"

INVENTORY="$(jq -n \
  --arg generated_utc "${TIMESTAMP}" \
  --arg os "${PRETTY_OS}" \
  --arg arch "${ARCH}" \
  --arg kernel "${KERNEL}" \
  --argjson nvidia_driver "${NVIDIA_DRIVER}" \
  --argjson packages "${PKGS_JSON}" \
  '{
    schema_version: "1.0.0",
    generated_utc: $generated_utc,
    host: {
      os: $os,
      architecture: $arch,
      kernel: $kernel,
      nvidia_driver_version: $nvidia_driver
    },
    package_count: ($packages | length),
    packages: $packages
  }')"

if [[ -n "${OUT_FILE}" ]]; then
  mkdir -p "$(dirname "${OUT_FILE}")"
  printf '%s\n' "${INVENTORY}" > "${OUT_FILE}"
  echo "Wrote inventory ($(printf '%s' "${INVENTORY}" | jq '.package_count') packages) to ${OUT_FILE}"
else
  printf '%s\n' "${INVENTORY}"
fi
