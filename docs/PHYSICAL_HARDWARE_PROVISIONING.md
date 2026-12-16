# Physical Hardware Provisioning Reference

This guide summarizes verified provisioning workflows for physical NVIDIA hardware targets. All physical disk, USB, and firmware actions are performed **manually by an operator**—never automatically by Baseline scripts.

## 1. NVIDIA DGX Spark Founders Edition (GB10)

- **Reference Profile:** `profiles/dgx-spark-reference/profile.yaml`
- **Manifest:** `manifests/dgx-spark/dgx-spark-gb10.json`
- **Power Prerequisite:** Always use the supplied **240W USB-PD power adapter**. Lower-rated adapters can cause throttling, boot failures, or unexpected shutdowns.
- **Factory Recovery:** Download the `.tar.gz` recovery archive from `developer.nvidia.com` and build the bootable USB drive using NVIDIA's `CreateUSBKey` script. Never use Enterprise DGX OS 7 ARM64 ISO images.
- **Automated First-Boot (`cloud-init`):** On October 2026 Release (`DGX OS 7.6.0` / `nvidia-spark-cloud-init`) and later, place `meta-data` and `user-data` (staged via `./scripts/prepare-nvidia-provisioning.sh --target dgx-spark`) on a FAT32 USB partition labeled `OEMDATA`, and attach before power-on.
- **Post-Install Verification:**
  - Confirm `uname -r` reports `7.0.0-1019` (4 KB `linux-nvidia`).
  - Confirm `nvidia-smi` reports Driver `580.178.04` (note: `Memory-Usage: Not Supported` is expected on iGPU UMA).
  - Confirm `rdma-core` Inbox OFED `50.0-2` is active and neither `doca-ofed` nor `nvidia-fabricmanager` is installed.

## 2. Third-Party OEM GB10 Systems

- Partner GB10 systems (e.g., Dell Pro Max with Grace Blackwell) use vendor-distributed recovery images and OEM firmware schedules. Confirm OEM release notes before applying any `OEMDATA` `cloud-init` automation.

## 3. NVIDIA DGX Station (GB300 Grace Blackwell Ultra)

- **Reference Profile:** `profiles/dgx-station-reference/profile.yaml`
- **Manifest:** `manifests/dgx-station/dgx-station-gb300.json`
- **Provisioning:** Re-image via OEM recovery image over USB or BMC Virtual Media (Redfish).
- **Key Differences vs. DGX Spark:** Uses 64 KB `linux-nvidia-64k` kernel, **DOCA-OFED** for ConnectX-8 800 Gb/s SuperNIC, 2× OS RAID-1 Gen5 NVMe + 2× Gen6 NVMe data drives, and BMC Redfish firmware updates.

## 4. AMD64 Workstations with NVIDIA RTX PRO 6000 Blackwell

- Install unmodified Ubuntu 24.04.5 LTS (`ubuntu-24.04.5-live-server-amd64.iso` or `24.04.5.1-desktop-amd64.iso`).
- Configure official CUDA Compute APT (`cuda-keyring_1.1-1_all.deb` from `developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/`).
- Install `nvidia-driver-pinning-580` and `nvidia-driver-580-open` (or latest validated R580/R620 LTS branch) plus `cuda-toolkit-13-0`, `docker-ce`, and `nvidia-container-toolkit`.
