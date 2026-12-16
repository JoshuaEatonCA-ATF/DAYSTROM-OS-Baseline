# Software Supply-Chain Security and Package Verification

This document defines the baseline supply-chain security controls preserved from Ubuntu 24.04 LTS (Noble Numbat) and NVIDIA DGX OS 7.

## 1. Package Signature Verification

- **APT deb822 `Signed-By` Scoping:** Every APT repository MUST be configured in deb822 `.sources` format under `/etc/apt/sources.list.d/` with an explicit `Signed-By:` path pointing to its dedicated keyring under `/usr/share/keyrings/`. Do not use deprecated global `apt-key`.
- **Cryptographic Key Strength:** Ubuntu 24.04 APT requires RSA >= 2048-bit, Ed25519, or Ed448 signing keys (1024-bit RSA is deprecated/rejected).
- **Official Keyrings:**
  - Canonical Ubuntu Archive: `/usr/share/keyrings/ubuntu-archive-keyring.gpg`
  - NVIDIA Base OS 7: `/usr/share/keyrings/dgx_debian_prod.gpg` (acquired via `dgx-repo-files.tgz` / `nvidia-repo-keys`)
  - NVIDIA CUDA Compute: `/usr/share/keyrings/cuda_debian_prod.gpg` (acquired via `cuda-keyring_1.1-1_all.deb`)
  - NVIDIA DOCA (non-Spark platforms): `/usr/share/keyrings/GPG-KEY-Mellanox.gpg` and `/usr/share/keyrings/nvidia-doca-debian-gpg-public-key.gpg`
- **Air-Gapped Local Mirrors:** NVIDIA's minimal `OEMDATA` local mirror workflow uses `[trusted=yes]` only on isolated, operator-controlled installation networks. Never enable `[trusted=yes]` on general-purpose or internet-facing networks.

## 2. Image & Artifact Checksum Verification

- Ubuntu ISOs and Cloud Images MUST be verified against official `SHA256SUMS` and `SHA256SUMS.gpg` using `scripts/verify-checksums.sh`.
- Enterprise DGX OS 7 ISOs MUST be verified against the MD5 digests published in the official NVIDIA DGX OS 7 Release Notes.
- DGX Spark Founders Edition recovery `.tar.gz` archives MUST be downloaded directly from `developer.nvidia.com`.

## 3. Software Bill of Materials (SBOM) & Dependency Auditing

- **Host Inventory Export:** Run `scripts/generate-inventory.sh --output inventories/local-host.json` to capture every installed `dpkg` package, exact version, architecture, kernel, and driver version.
- **Standard SBOM Generation (Recommended on Deployed Nodes):** Generate SPDX 2.3 or CycloneDX 1.5 SBOMs from live rootfs or container images using standard tools (e.g., `syft`, `dpkg-query` exporters) and audit CVEs against the Canonical Ubuntu Security Notice (USN) feed and NVIDIA Product Security Bulletins (`https://www.nvidia.com/en-us/security/`).
- **CI Hygiene:** `DAYSTROM-OS-Baseline` enforces automated secret detection, forbidden binary checks, and pinned GitHub Action commit SHAs.
