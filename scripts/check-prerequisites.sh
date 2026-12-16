#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: check-prerequisites.sh
# Purpose: Inspect host OS, CPU architecture, required/optional CLI tools, disk space, and GPU/virtualization state.
# Safety: Read-only; performs no system modifications.

set -euo pipefail

JSON_OUTPUT=false

usage() {
  cat <<'EOF'
Usage: check-prerequisites.sh [--json] [--help]

Checks host prerequisites for working with DAYSTROM-OS-Baseline.
Read-only: makes no changes to the host system.

Options:
  --json    Emit machine-readable JSON summary
  --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --json) JSON_OUTPUT=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

OS_ID="unknown"
OS_VERSION="unknown"
OS_CODENAME="unknown"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  OS_ID="${ID:-unknown}"
  OS_VERSION="${VERSION_ID:-unknown}"
  OS_CODENAME="${VERSION_CODENAME:-unknown}"
fi

ARCH="$(uname -m)"
KERNEL="$(uname -r)"
VIRT="none"
if command -v systemd-detect-virt >/dev/null 2>&1; then
  VIRT="$(systemd-detect-virt 2>/dev/null || true)"
  [[ -n "${VIRT}" ]] || VIRT="none"
fi

GPU_DETECTED=false
if command -v nvidia-smi >/dev/null 2>&1 && nvidia-smi -L >/dev/null 2>&1; then
  GPU_DETECTED=true
fi

REQUIRED_TOOLS=(bash curl git jq python3 sha256sum)
OPTIONAL_TOOLS=(gpg shellcheck yamllint dpkg-query apt-cache fwupdmgr nvidia-smi)

MISSING_REQUIRED=()
for tool in "${REQUIRED_TOOLS[@]}"; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    MISSING_REQUIRED+=("${tool}")
  fi
done

MISSING_OPTIONAL=()
for tool in "${OPTIONAL_TOOLS[@]}"; do
  if ! command -v "${tool}" >/dev/null 2>&1; then
    MISSING_OPTIONAL+=("${tool}")
  fi
done

DISK_AVAIL_KB="$(df -Pk . | awk 'NR==2 {print $4}')"

if [[ "${JSON_OUTPUT}" == true ]]; then
  req_json="[]"
  if [[ ${#MISSING_REQUIRED[@]} -gt 0 ]]; then
    req_json="$(printf '%s\n' "${MISSING_REQUIRED[@]}" | jq -R . | jq -s .)"
  fi
  opt_json="[]"
  if [[ ${#MISSING_OPTIONAL[@]} -gt 0 ]]; then
    opt_json="$(printf '%s\n' "${MISSING_OPTIONAL[@]}" | jq -R . | jq -s .)"
  fi
  jq -n \
    --arg os_id "${OS_ID}" \
    --arg os_version "${OS_VERSION}" \
    --arg os_codename "${OS_CODENAME}" \
    --arg arch "${ARCH}" \
    --arg kernel "${KERNEL}" \
    --arg virtualization "${VIRT}" \
    --argjson nvidia_gpu_detected "${GPU_DETECTED}" \
    --argjson disk_available_kb "${DISK_AVAIL_KB}" \
    --argjson missing_required "${req_json}" \
    --argjson missing_optional "${opt_json}" \
    '{
      os_id: $os_id,
      os_version: $os_version,
      os_codename: $os_codename,
      architecture: $arch,
      kernel: $kernel,
      virtualization: $virtualization,
      nvidia_gpu_detected: $nvidia_gpu_detected,
      disk_available_kb: $disk_available_kb,
      missing_required_tools: $missing_required,
      missing_optional_tools: $missing_optional
    }'
else
  echo "=== DAYSTROM OS Baseline — Host Prerequisite Check ==="
  echo "OS:              ${OS_ID} ${OS_VERSION} (${OS_CODENAME})"
  echo "Architecture:    ${ARCH}"
  echo "Kernel:          ${KERNEL}"
  echo "Virtualization:  ${VIRT}"
  echo "NVIDIA GPU:      ${GPU_DETECTED}"
  echo "Disk Available:  $((DISK_AVAIL_KB / 1024)) MiB"
  echo ""
  if [[ ${#MISSING_REQUIRED[@]} -eq 0 ]]; then
    echo "Required tools:  OK (${REQUIRED_TOOLS[*]})"
  else
    echo "Required tools:  MISSING -> ${MISSING_REQUIRED[*]}" >&2
  fi
  if [[ ${#MISSING_OPTIONAL[@]} -eq 0 ]]; then
    echo "Optional tools:  ALL PRESENT"
  else
    echo "Optional tools:  absent -> ${MISSING_OPTIONAL[*]}"
  fi
fi

if [[ ${#MISSING_REQUIRED[@]} -gt 0 ]]; then
  exit 1
fi
