#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: setup-ubuntu-reference.sh
# Purpose: Idempotently install the unmodified Ubuntu 24.04 LTS reference profile packages
#          (core verification & inspection tools, optional dev toolchain).
# Safety: Supports --dry-run (default if --apply is omitted). Never modifies bootloader,
#         kernel, partitions, or proprietary firmware.

set -euo pipefail

DRY_RUN=true
WITH_DEV=false

usage() {
  cat <<'EOF'
Usage: setup-ubuntu-reference.sh [--dry-run | --apply] [--with-dev] [--help]

Establishes a generic unmodified Ubuntu 24.04 LTS reference package environment
matching profiles/ubuntu-reference/profile.yaml.

Safety: Defaults to --dry-run unless --apply is explicitly passed.

Options:
  --dry-run     Show apt commands without modifying the system (default)
  --apply       Execute apt-get update and package installation (requires root/sudo)
  --with-dev    Include optional development toolchain (build-essential, cmake, ninja-build, git, python3-venv)
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dry-run) DRY_RUN=true; shift ;;
    --apply) DRY_RUN=false; shift ;;
    --with-dev) WITH_DEV=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  if [[ "${ID:-}" != "ubuntu" || "${VERSION_ID:-}" != "24.04" ]]; then
    echo "WARNING: Expected Ubuntu 24.04 LTS, detected ${PRETTY_NAME:-unknown}." >&2
  fi
fi

PACKAGES=(
  ca-certificates
  curl
  gnupg
  jq
  lsb-release
  sysstat
  lm-sensors
  pciutils
  usbutils
  iproute2
  ethtool
  nvme-cli
)

if [[ "${WITH_DEV}" == true ]]; then
  PACKAGES+=(
    build-essential
    cmake
    ninja-build
    git
    python3
    python3-venv
  )
fi

echo "=== DAYSTROM OS Baseline — Ubuntu 24.04 Reference Setup ==="
echo "Architecture: $(uname -m)"
echo "Mode:         $([[ "${DRY_RUN}" == true ]] && echo "DRY-RUN" || echo "APPLY")"
echo "Packages:     ${PACKAGES[*]}"

if [[ "${DRY_RUN}" == true ]]; then
  echo "[DRY-RUN] sudo apt-get update"
  echo "[DRY-RUN] sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends ${PACKAGES[*]}"
  echo "Dry-run complete. Pass --apply to execute."
  exit 0
fi

SUDO=""
if [[ "$(id -u)" -ne 0 ]]; then
  SUDO="sudo"
fi

${SUDO} apt-get update
${SUDO} env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${PACKAGES[@]}"
echo "Ubuntu 24.04 reference packages installed successfully."
