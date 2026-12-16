#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: prepare-nvidia-provisioning.sh
# Purpose: Generate a safe, non-destructive staging directory and operator checklist
#          for NVIDIA DGX Spark Founders Edition or DGX Station GB300 provisioning.
# Safety: NEVER formats USB drives, flashes firmware, modifies bootloaders, or reimages hardware.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
TARGET="dgx-spark"
STAGE_DIR="./out/nvidia-provisioning-stage"
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: prepare-nvidia-provisioning.sh [--target dgx-spark|dgx-station] [--stage-dir DIR] [--dry-run] [--help]

Prepares non-destructive provisioning reference templates and an operator checklist
for physical NVIDIA hardware. Does NOT format disks, flash firmware, or download
proprietary NVIDIA recovery archives automatically.

Options:
  --target NAME     Target platform: dgx-spark (default) or dgx-station
  --stage-dir DIR   Local staging directory (default: ./out/nvidia-provisioning-stage)
  --dry-run         Display planned actions without writing files
  -h, --help        Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --stage-dir) STAGE_DIR="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "${TARGET}" != "dgx-spark" && "${TARGET}" != "dgx-station" ]]; then
  echo "ERROR: Unsupported target '${TARGET}'. Use 'dgx-spark' or 'dgx-station'." >&2
  exit 2
fi

echo "=== DAYSTROM OS Baseline — NVIDIA Provisioning Preparation (${TARGET}) ==="
echo "Staging directory: ${STAGE_DIR}"
echo "Dry-run mode:      ${DRY_RUN}"

if [[ "${DRY_RUN}" == true ]]; then
  echo "[DRY-RUN] Would create staging directory: ${STAGE_DIR}"
  if [[ "${TARGET}" == "dgx-spark" ]]; then
    echo "[DRY-RUN] Would copy DGX Spark OEMDATA cloud-init examples (meta-data, user-data)"
    echo "[DRY-RUN] Would copy ARM64 NVIDIA APT reference template"
  else
    echo "[DRY-RUN] Would copy DGX Station GB300 APT reference template and OEM provisioning checklist"
  fi
  echo "[DRY-RUN] Would write operator checklist: ${STAGE_DIR}/PROVISIONING_CHECKLIST.md"
  echo "Dry-run complete. No disk, USB, firmware, or system operations performed."
  exit 0
fi

mkdir -p "${STAGE_DIR}"

if [[ "${TARGET}" == "dgx-spark" ]]; then
  mkdir -p "${STAGE_DIR}/oemdata-template"
  cp "${REPO_ROOT}/provisioning/cloud-init/dgx-spark-oemdata-meta-data.example" "${STAGE_DIR}/oemdata-template/meta-data"
  cp "${REPO_ROOT}/provisioning/cloud-init/dgx-spark-oemdata-user-data.yaml.example" "${STAGE_DIR}/oemdata-template/user-data"
  cp "${REPO_ROOT}/configurations/apt/nvidia-dgx-arm64.sources.template" "${STAGE_DIR}/nvidia-dgx-arm64.sources.template"

  cat > "${STAGE_DIR}/PROVISIONING_CHECKLIST.md" <<'EOF'
# NVIDIA DGX Spark Founders Edition — Operator Provisioning Checklist

> **SAFETY:** This checklist is manually executed by a human operator on physical DGX Spark hardware.
> Never apply Enterprise DGX OS 7 ARM64 ISO images to a DGX Spark Founders Edition unit.

1. **Verify Hardware & Edition:** Confirm whether the unit is a Founders Edition or an OEM GB10 partner system (OEM units require OEM recovery media).
2. **Acquire Official Recovery Media (if < Oct 2026 release):**
   - Download the official `.tar.gz` recovery archive directly from `https://developer.nvidia.com/` following `https://docs.nvidia.com/dgx/dgx-spark/system-recovery.html`.
   - Use NVIDIA's included `CreateUSBKey.sh` / `CreateUSBKeyMacOS.sh` / `CreateUSBKey.cmd` on a >=16 GB USB flash drive.
3. **Customize cloud-init Seed (`oemdata-template/`):**
   - Replace `replace-with-approved-admin-user` and the SSH public key in `user-data`.
   - Never store cleartext production passwords on FAT32 USB media.
   - Label the FAT32 partition exactly `OEMDATA` (uppercase).
4. **First Boot & Verification:**
   - Attach the `OEMDATA` USB drive **before power-on**.
   - Verify `/var/log/oem-iso-cfg.log` and `/var/log/cloud-init-output.log`.
   - Confirm versions against `manifests/dgx-spark/dgx-spark-gb10.json`:
     - DGX OS `7.6.0`, Kernel `7.0.0-1019` (4 KB `linux-nvidia`), Driver `580.178.04`, CUDA `13.0.3`, TensorRT `10.14.1`.
   - Verify `nvidia-fabricmanager` and `doca-ofed` are **NOT** installed (Spark uses Inbox OFED `50.0-2`).
EOF
else
  cp "${REPO_ROOT}/configurations/apt/nvidia-dgx-arm64.sources.template" "${STAGE_DIR}/nvidia-dgx-arm64.sources.template"
  cat > "${STAGE_DIR}/PROVISIONING_CHECKLIST.md" <<'EOF'
# NVIDIA DGX Station (GB300 Grace Blackwell Ultra) — Operator Provisioning Checklist

1. **Acquire OEM Recovery Image:** Obtain the official recovery image from the hardware OEM repository (USB or BMC Virtual Media).
2. **Firmware Verification:** Use BMC Redfish `UpdateService` and OEM-signed UEFI capsules. Keep UEFI Secure Boot and TPM 2.0 enabled.
3. **Kernel & Stack Verification:** Confirm against `manifests/dgx-station/dgx-station-gb300.json`:
   - 64 KB page-size NVIDIA ARM64 kernel (`linux-nvidia-64k-hwe-24.04`)
   - NVIDIA Open GPU Kernel Modules (`nvidia-driver-580-open`), CUDA 13.x, DCGM, Docker CE + NVIDIA Container Toolkit
   - NVIDIA DOCA-OFED host drivers for ConnectX-8 800 Gb/s SuperNIC.
EOF
fi

echo "Prepared non-destructive staging bundle in: ${STAGE_DIR}"
