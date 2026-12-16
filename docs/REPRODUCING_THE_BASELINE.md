# Reproducing the DAYSTROM OS Baseline Without Proprietary Components in GitHub

This guide explains how any developer or systems engineer can deterministically reproduce the **DAYSTROM OS — Baseline v0.0.1** reference environments (`ubuntu-reference`, `virtual-arm64`, `virtual-amd64`, `dgx-spark-reference`, and `dgx-station-reference`) without storing proprietary NVIDIA binaries, firmware capsules, OS ISOs, or cryptographic keys inside GitHub.

---

## Why Proprietary Artifacts Are Excluded from GitHub

1. **Licensing Compliance:** NVIDIA DGX OS 7 ISOs, DGX Spark recovery `.tar.gz` archives, CUDA/cuDNN/TensorRT/DOCA binary packages, and UEFI/EC/TPM/SoC firmware capsules are governed by proprietary NVIDIA or OEM EULAs that prohibit unauthorized redistribution.
2. **Repository Hygiene & Storage Efficiency:** Committing multi-gigabyte ISOs or firmware images bloats Git history and breaks lightweight developer cloning.
3. **Cryptographic Trust Root:** Acquiring packages and keys directly from official Canonical (`ubuntu.com`) and NVIDIA (`nvidia.com`) endpoints preserves the original vendor chain of trust.

---

## Path A: Reproducing the Generic Ubuntu 24.04.5 LTS Reference Environment (AMD64 or ARM64)

### 1. Fetch & Verify Official Canonical Metadata

```bash
./scripts/check-prerequisites.sh
./scripts/fetch-upstream-metadata.sh --ubuntu-only --out-dir ./upstream-cache
```

### 2. Download & Cryptographically Verify the Official Ubuntu 24.04.5 Image

- **AMD64 Server ISO:**
  - URL: `https://releases.ubuntu.com/24.04/ubuntu-24.04.5-live-server-amd64.iso`
  - Expected SHA-256 (verified `2026-12-16`): `97f3d7ffb032c3eb3b23d2c8be9cc76e60c2c1f2c0146ba5ba9fe01cafae0fd8`
- **ARM64 Server ISO:**
  - URL: `https://cdimage.ubuntu.com/releases/24.04/release/ubuntu-24.04.5-live-server-arm64.iso`
  - Expected SHA-256 (verified `2026-12-16`): `f12484464c7d4d73e2167e0a7dbda1e669f8fae9bcf778dc0944937034b320cb`
- **Cloud Images (for Virtual Environments):**
  - `noble-server-cloudimg-amd64.img` (`20261215`) — SHA-256: `8b30889c4dd7210ebb9a875fb57ea0a678064afcbeea2c73fc921352dacf8757`
  - `noble-server-cloudimg-arm64.img` (`20261215`) — SHA-256: `988fa609ca9078ab9374d7574adb0c86ff108340a1afd24e1131018dcf9fb6c5`

Verify your downloaded image before booting:

```bash
./scripts/verify-checksums.sh \
  --sums ./upstream-cache/ubuntu/releases-amd64-SHA256SUMS \
  --sig ./upstream-cache/ubuntu/releases-amd64-SHA256SUMS.gpg \
  --file /path/to/ubuntu-24.04.5-live-server-amd64.iso
```

### 3. Apply the Unmodified Ubuntu Reference Package Profile

Inside the installed Ubuntu 24.04.5 LTS instance:

```bash
./scripts/setup-ubuntu-reference.sh --dry-run
# Review the package list, then run:
./scripts/setup-ubuntu-reference.sh --apply --with-dev
./scripts/generate-inventory.sh --output ./inventories/local-ubuntu-reference.json
```

---

## Path B: Reproducing the NVIDIA DGX Spark Founders Edition Reference Environment

1. **Generate the Non-Destructive Staging Checklist:**
   ```bash
   ./scripts/prepare-nvidia-provisioning.sh --target dgx-spark --stage-dir ./out/spark-stage
   ```
2. **Acquire Official Recovery Media Directly from NVIDIA (Outside Git):**
   - Download the DGX Spark Founders Edition `.tar.gz` recovery archive directly from `https://developer.nvidia.com/` (per <https://docs.nvidia.com/dgx/dgx-spark/system-recovery.html>; no enterprise account required for Founders Edition).
   - Never substitute the Enterprise DGX OS 7 ARM64 ISO.
3. **Prepare USB Media & Optional `OEMDATA` cloud-init Partition:**
   - Use NVIDIA's bundled `CreateUSBKey.sh` / `CreateUSBKeyMacOS.sh` / `CreateUSBKey.cmd`.
   - For automated provisioning on October 2026 Release+, populate a FAT32 partition labeled `OEMDATA` with your customized `meta-data` and `user-data` from `./out/spark-stage/oemdata-template/`.
4. **Verify Post-Install State Against Manifest:**
   - Run `./scripts/generate-inventory.sh` on the DGX Spark and compare versions against `manifests/dgx-spark/dgx-spark-gb10.json` (DGX OS `7.6.0`, Kernel `7.0.0-1019`, Driver `580.178.04`, CUDA `13.0.3`, TensorRT `10.14.1`, Inbox OFED `50.0-2`, and NO `nvidia-fabricmanager` or `doca-ofed`).

---

## Path C: Air-Gapped Local Mirror Reproduction (Optional Enterprise Workflow)

For offline or isolated labs, follow NVIDIA's official *Custom Installation with cloud-init* guide (<https://docs.nvidia.com/dgx/dgx-spark/enterprise-custom-install.html>) to host:
- A local Ubuntu Ports APT mirror (`ports.ubuntu.com/ubuntu-ports/`) or curated `dpkg-scanpackages` repository under `/deb-repo/`
- A partial LVFS firmware mirror (`~50 MB`) using `sync-pulp.py --guid-file=guids.txt` under `/lvfs-mirror/`

Store mirrored packages and firmware on dedicated internal lab storage—**never** inside GitHub.
