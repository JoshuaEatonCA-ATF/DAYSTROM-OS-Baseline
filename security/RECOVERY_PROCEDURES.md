# Baseline System Recovery Procedures

> **Critical Compatibility Warning:** Do **NOT** assume that Enterprise DGX OS 7 ISOs, DGX Spark Founders Edition recovery archives, and third-party OEM GB10/GB300 images are interchangeable. Using the wrong recovery media can fail to boot or leave firmware uninitialized.

## 1. NVIDIA DGX Spark Founders Edition (GB10)

- **Official Documentation:** <https://docs.nvidia.com/dgx/dgx-spark/system-recovery.html>
- **Media Format:** `.tar.gz` archive (NOT an ISO), downloadable from `developer.nvidia.com` without an enterprise account.
- **Prerequisites:** >= 16 GB USB flash drive, direct USB keyboard (avoid Bluetooth keyboards), HDMI display.
- **Procedure Overview:**
  1. Extract the official `.tar.gz` archive and run NVIDIA's `CreateUSBKey.sh` (Linux), `CreateUSBKeyMacOS.sh` (macOS), or `CreateUSBKey.cmd` (Windows).
  2. Disconnect other external storage devices, enter UEFI (`Esc`/`Del`), load Optimized Defaults (`Save & Exit -> Restore Defaults`), reboot, and select the USB drive via `Boot Override`.
  3. Confirm `[START RECOVERY]` to reflash the internal NVMe SSD and restore factory firmware/OS state (**erases all internal data**).
- **Non-Destructive Repair:** To recover files or boot a previous kernel without erasing the SSD, follow NVIDIA's *System Repair* workflow (booting a prior GRUB kernel or Ubuntu ARM64 live USB).

## 2. Third-Party OEM GB10 Systems

- Partner GB10 systems (e.g., Dell Pro Max with Grace Blackwell and other OEM variants) distribute recovery media exclusively through their respective OEM support portals (for example, by Service Tag). Always follow OEM recovery instructions.

## 3. NVIDIA DGX Station (GB300 Grace Blackwell Ultra)

- Re-imaging uses OEM-supplied recovery images delivered via bootable USB or BMC Virtual Media (Redfish).

## 4. Enterprise DGX Servers (DGX OS 7)

- Re-imaging uses the official Enterprise DGX OS 7 ISO (e.g., `DGXOS-7.6.0-2026-08-27-21-14-28-amd64.iso` or `arm64.iso`) obtained via NVIDIA Enterprise Support, booted via BMC Virtual Media or USB, and verified against NVIDIA's published MD5 checksums.

## 5. Generic Ubuntu 24.04.5 LTS (ARM64 / AMD64)

- Reinstall from verified Canonical `ubuntu-24.04.5-live-server-{amd64,arm64}.iso` or re-provision virtual environments from `noble-server-cloudimg-{amd64,arm64}.img` + `cloud-init`.
