# Provisioning Templates and Reference Workflows

This directory provides reproducible, non-destructive `cloud-init` seed templates for both virtual Ubuntu 24.04 LTS development environments and physical NVIDIA DGX Spark Founders Edition systems.

## 1. Virtual Environments (`virtual-arm64` / `virtual-amd64`)

Use [`cloud-init/virtual-ubuntu-user-data.yaml.example`](cloud-init/virtual-ubuntu-user-data.yaml.example) with Canonical's official Noble cloud images (`noble-server-cloudimg-arm64.img` or `noble-server-cloudimg-amd64.img`) via Multipass, UTM, Lima, or QEMU/KVM.

- Replace the SSH public key placeholder before launching.
- Never commit real credentials or private keys to Git.

## 2. NVIDIA DGX Spark Founders Edition (`OEMDATA` USB Workflow)

Per NVIDIA's official *Custom Installation with cloud-init* documentation (verified December 2026):

- **Minimum Release:** October 2026 Release or later (`nvidia-spark-cloud-init` preinstalled). Earlier systems must first be reflashed using the official Founders Edition `.tar.gz` recovery archive from `developer.nvidia.com`.
- **Partition Requirements:**
  - Filesystem: `FAT32` (`vfat`) or `ISO 9660`
  - Label: **`OEMDATA`** (exact uppercase, case-sensitive)
  - Mandatory root files: `meta-data` and `user-data`
  - Optional root files: `hook.sh`, `debs/`, `firmware/`, `apt-repo.url`, `apt-packages.txt`, `lvfs-mirror.url`
- **Boot Timing:** Attach the `OEMDATA` USB drive **before power-on**. If attached during or after boot, `systemd` ignores it silently.
- **Air-Gapped Local Mirror:** NVIDIA documents hosting a unified HTTP server (port 8080 or 80) serving `deb-repo/` (indexed with `dpkg-scanpackages`) and `lvfs-mirror/` (synced via LVFS `sync-pulp.py` with a device `guids.txt` partial mirror of ~50 MB).

> **Safety Rule:** Scripts in `DAYSTROM-OS-Baseline` will **never** automatically partition USB drives, wipe filesystems, flash firmware, or reimage physical systems. Use `scripts/prepare-nvidia-provisioning.sh` to generate a verified, non-destructive staging directory and checklist for manual operator review.
