#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: fetch-upstream-metadata.sh
# Purpose: Reproducibly fetch official Ubuntu 24.04.5 LTS and NVIDIA APT metadata/checksum files
#          into a local git-ignored cache directory without downloading multi-GB OS images.
# Safety: Idempotent, non-destructive, supports --dry-run.

set -euo pipefail

DRY_RUN=false
OUT_DIR="./upstream-cache"
INCLUDE_NVIDIA=true

usage() {
  cat <<'EOF'
Usage: fetch-upstream-metadata.sh [OPTIONS]

Retrieves official Ubuntu 24.04 LTS and NVIDIA DGX/CUDA metadata files
(SHA256SUMS, SHA256SUMS.gpg, InRelease, and .manifest files) for offline
inspection and cryptographic verification. Does NOT download large ISOs or .debs.

Options:
  --out-dir DIR       Output directory (default: ./upstream-cache)
  --ubuntu-only       Skip NVIDIA metadata endpoints
  --dry-run           Print planned downloads without performing network I/O
  -h, --help          Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --out-dir) OUT_DIR="$2"; shift 2 ;;
    --ubuntu-only) INCLUDE_NVIDIA=false; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

fetch_file() {
  local url="$1"
  local dest="$2"
  if [[ "${DRY_RUN}" == true ]]; then
    echo "[DRY-RUN] curl -fsSL '${url}' -o '${dest}'"
    return 0
  fi
  mkdir -p "$(dirname "${dest}")"
  echo "Fetching: ${url}"
  curl -fsSL --retry 3 --connect-timeout 15 "${url}" -o "${dest}"
}

echo "=== DAYSTROM OS Baseline — Upstream Metadata Retrieval ==="
echo "Output directory: ${OUT_DIR}"
echo "Dry-run mode:     ${DRY_RUN}"

# Ubuntu 24.04.5 LTS official checksums, signatures, and manifests
fetch_file "https://releases.ubuntu.com/24.04/SHA256SUMS" "${OUT_DIR}/ubuntu/releases-amd64-SHA256SUMS"
fetch_file "https://releases.ubuntu.com/24.04/SHA256SUMS.gpg" "${OUT_DIR}/ubuntu/releases-amd64-SHA256SUMS.gpg"
fetch_file "https://releases.ubuntu.com/24.04/ubuntu-24.04.5-live-server-amd64.manifest" "${OUT_DIR}/ubuntu/ubuntu-24.04.5-live-server-amd64.manifest"

fetch_file "https://cdimage.ubuntu.com/releases/24.04/release/SHA256SUMS" "${OUT_DIR}/ubuntu/cdimage-arm64-SHA256SUMS"
fetch_file "https://cdimage.ubuntu.com/releases/24.04/release/SHA256SUMS.gpg" "${OUT_DIR}/ubuntu/cdimage-arm64-SHA256SUMS.gpg"
fetch_file "https://cdimage.ubuntu.com/releases/24.04/release/ubuntu-24.04.5-live-server-arm64.manifest" "${OUT_DIR}/ubuntu/ubuntu-24.04.5-live-server-arm64.manifest"

fetch_file "https://cloud-images.ubuntu.com/noble/current/SHA256SUMS" "${OUT_DIR}/ubuntu/cloudimg-noble-SHA256SUMS"
fetch_file "https://cloud-images.ubuntu.com/noble/current/SHA256SUMS.gpg" "${OUT_DIR}/ubuntu/cloudimg-noble-SHA256SUMS.gpg"
fetch_file "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.manifest" "${OUT_DIR}/ubuntu/noble-server-cloudimg-amd64.manifest"
fetch_file "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-arm64.manifest" "${OUT_DIR}/ubuntu/noble-server-cloudimg-arm64.manifest"

if [[ "${INCLUDE_NVIDIA}" == true ]]; then
  fetch_file "https://repo.download.nvidia.com/baseos/ubuntu/noble/arm64/dists/noble-updates/InRelease" "${OUT_DIR}/nvidia/baseos-arm64-noble-updates.InRelease"
  fetch_file "https://repo.download.nvidia.com/baseos/ubuntu/noble/x86_64/dists/noble-updates/InRelease" "${OUT_DIR}/nvidia/baseos-x86_64-noble-updates.InRelease"
  fetch_file "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/sbsa/InRelease" "${OUT_DIR}/nvidia/cuda-ubuntu2404-sbsa.InRelease"
  fetch_file "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/InRelease" "${OUT_DIR}/nvidia/cuda-ubuntu2404-x86_64.InRelease"
fi

if [[ "${DRY_RUN}" == false ]]; then
  date -u +"%Y-%m-%dT%H:%M:%SZ" > "${OUT_DIR}/RETRIEVED_UTC"
  echo "Done. Metadata saved under ${OUT_DIR}."
else
  echo "Dry-run complete. No files were downloaded or modified."
fi
