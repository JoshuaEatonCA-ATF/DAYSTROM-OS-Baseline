# DAYSTROM OS — Baseline Licensing and Redistribution Policy

## Core Rules

1. **Preserve Upstream Attribution:** All Ubuntu, Canonical, GNU, Linux, NVIDIA, and third-party copyright notices, license files, and trademark statements MUST remain intact.
2. **Zero Proprietary Redistribution:** Proprietary NVIDIA software—including DGX Spark Founders Edition recovery `.tar.gz` archives, Enterprise DGX OS ISOs, CUDA/cuDNN/TensorRT/DOCA binary `.deb` packages, GSP/UEFI/EC/TPM/SoC firmware capsules (`.cab`/`.cap`), and third-party OEM recovery images—MUST NEVER be committed to `DAYSTROM-OS-Baseline`.
3. **No License Bypass:** Automation in this repository MUST NOT bypass NVIDIA End User License Agreements (EULAs), authentication portals, or hardware support gates. When administrators use NVIDIA's documented `cloud-init` / `OEMDATA` workflows, NVIDIA explicitly notes that the administrator accepts the NVIDIA Software License Agreement (including the CUDA EULA) on behalf of the customer.
4. **Copyleft Compliance:** Components under GPL-2.0, GPL-3.0, and LGPL-2.1 (Linux kernel, glibc, systemd, coreutils, GRUB, fwupd, etc.) remain unmodified in Baseline and are acquired directly from signed Canonical Ubuntu repositories with corresponding source packages available via `deb-src` / Launchpad Git.
5. **CI Enforcement:** `.github/workflows/ci-validate.yml` and `tests/test-security-hygiene.sh` verify that no forbidden binary archives, firmware files, or key materials enter the repository and that `licenses/COMPONENT_LICENSES.json` remains valid and complete.

See also [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md) and [`sources/UPSTREAM_SOURCES.json`](../sources/UPSTREAM_SOURCES.json).
