# Architectural Boundary: Baseline Security vs. Project TRON

Within **Project DAYSTROM**, specialized security enforcement, cryptographic attestation, policy governance, and inter-node trust infrastructure will be provided by **Project TRON**.

## Strict Phase 1 Boundary

- **What `DAYSTROM-OS-Baseline` DOES include:**
  - Unmodified Ubuntu 24.04 LTS security defaults (AppArmor, unprivileged userns restrictions, `_FORTIFY_SOURCE=3`, ARM64 `-mbranch-protection=standard`, TLS 1.2+ enforcement, deb822 APT GPG verification).
  - Unmodified NVIDIA DGX OS 7 / DGX Spark platform security capabilities (UEFI Secure Boot, TPM 2.0, LVFS/JCat firmware verification, NVMe SED documentation).
  - Repository supply-chain hygiene (pinned CI actions, secret scanning, zero committed keys/credentials/proprietary binaries).

- **What `DAYSTROM-OS-Baseline` DOES NOT include:**
  - **No Project TRON implementation**, daemons, kernel LSM modules, custom attestation agents, or custom PKI infrastructure.
  - **No weakening** of upstream AppArmor profiles, Secure Boot, firewall rules, or APT signature verification.

Project TRON integration will occur in downstream **DAYSTROM-OS-Labs** and **DAYSTROM-OS** repositories and will be benchmarked against this unmodified Baseline.
