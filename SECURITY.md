# Security Policy — DAYSTROM OS Baseline

## 1. Security Philosophy

`DAYSTROM-OS-Baseline` preserves all upstream security mechanisms provided by Canonical Ubuntu 24.04 LTS and NVIDIA DGX OS 7 without weakening any default protection.

Detailed baseline security references are maintained in [`security/`](security/):
- [`security/SUPPLY_CHAIN.md`](security/SUPPLY_CHAIN.md) — APT deb822 `Signed-By` GPG verification, SHA-256 verification, SBOMs, and USN/NVIDIA CVE tracking.
- [`security/SECURE_BOOT_AND_TPM.md`](security/SECURE_BOOT_AND_TPM.md) — UEFI Secure Boot, TPM 2.0, LVFS/JCat firmware verification, and NVMe SED handling.
- [`security/RECOVERY_PROCEDURES.md`](security/RECOVERY_PROCEDURES.md) — Verified platform-specific recovery workflows.
- [`security/TRON_BOUNDARY.md`](security/TRON_BOUNDARY.md) — Architectural boundary separating Baseline from future **Project TRON**.
- [`configurations/security/baseline-security-controls.yaml`](configurations/security/baseline-security-controls.yaml) — Machine-readable reference of preserved upstream security controls.

## 2. Repository Integrity Rules

- **Zero Secrets or Key Material:** Never commit private keys, GPG keyrings, API tokens, passwords, or `.env` files. Enforced by `tests/test-security-hygiene.sh` and Gitleaks in CI.
- **Zero Proprietary Binaries:** Never commit OS ISOs, DGX Spark recovery archives, `.deb` packages, or firmware blobs.
- **No Destructive Automation:** No Baseline script flashes firmware, modifies UEFI/GRUB, wipes disks, or disables Secure Boot.
- **Least-Privilege CI:** All GitHub Actions workflows pin third-party actions to verified commit SHAs and declare `permissions: contents: read`.

## 3. Reporting Vulnerabilities

- **Upstream OS / NVIDIA Vulnerabilities:** Report Ubuntu security issues to Canonical Security (<https://ubuntu.com/security>) and NVIDIA driver/DGX/firmware issues to NVIDIA Product Security (<https://www.nvidia.com/en-us/security/>).
- **Repository Script / Configuration Issues:** Report directly to EATUN / Project DAYSTROM maintainers via private security contact or repository security advisories—do not disclose active secrets or exploits in public issues.
