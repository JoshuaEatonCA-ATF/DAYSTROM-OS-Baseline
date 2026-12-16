# Candidate Release Description: DAYSTROM OS — Baseline v0.0.1

> **Status:** Candidate release description prepared for review prior to PR merge and official GitHub Release publication. Do **not** publish until `init/baseline-v0.0.1` has been reviewed and merged by Joshua Eaton.

---

## DAYSTROM OS — Baseline v0.0.1 (Phase 1 Initialization)

**Baseline v0.0.1** establishes the initial unmodified, reproducible upstream reference platform for **Project DAYSTROM** (maintained by **EATUN**), anchored on **Ubuntu 24.04.5 LTS (Noble Numbat)** and **NVIDIA DGX OS 7.6.0 / DGX Spark (GB10 Grace Blackwell)**.

### Highlights

- **Verified Upstream Foundation (Retrieved `2026-12-16`):**
  - Ubuntu `24.04.5 LTS` (`amd64` & `arm64` Server/Desktop ISOs and `20261215` Noble cloud images with verified SHA-256 digests).
  - NVIDIA DGX Spark Founders Edition (`DGX OS 7.6.0`, Canonical NVIDIA 4 KB Kernel `7.0.0-1019`, Driver `580.178.04`, CUDA `13.0.3`, TensorRT `10.14.1`, Inbox OFED `50.0-2`, plus verified UEFI/EC/USB-PD/TPM/SoC firmware versions).
  - NVIDIA DGX Station GB300 (`linux-nvidia-64k` 64 KB kernel, DOCA-OFED, ConnectX-8 800 Gb/s) and Enterprise DGX OS `7.6.0` reference metadata.
- **Machine-Readable Platform Manifests & Schema:**
  - Four validated platform manifests (`manifests/{arm64,amd64,dgx-spark,dgx-station}/`) with strict provenance taxonomy (`documented`, `inspected`, `installed_verified`, `hardware_validation_pending`) and zero fabricated versions or checksums.
- **Reproducible, Safe Automation (`scripts/`):**
  - Idempotent, `--dry-run`-capable scripts for host prerequisite checks, upstream metadata retrieval, SHA-256/GPG verification, package inventory export, dependency checking, Ubuntu reference setup, non-destructive NVIDIA provisioning staging, and repository validation.
- **Hardware Matrix, Security & Benchmarking Frameworks:**
  - Full 8-platform compatibility matrix (`HARDWARE.md`) covering GB10, GB300, RTX PRO 6000 Blackwell, future unvalidated Vera Rubin, generic ARM64/AMD64, and virtual ARM64/AMD64 environments.
  - Preserved upstream security references (`security/`) explicitly bounded from future Project TRON.
  - 17-category benchmarking methodology and unmeasured JSON result templates (`benchmarks/`).
- **Automated Multi-Arch CI (`.github/workflows/`):**
  - SHA-pinned, least-privilege workflows validating repository structure, ShellCheck, `yamllint`, JSON Schema/manifests, licensing inventory, secret scanning (Gitleaks), and native AMD64 + ARM64 Ubuntu 24.04 smoke tests.

### Known Scope Boundaries

- No physical NVIDIA GPU/RDMA hardware benchmarks were executed during v0.0.1 initialization (`hardware_validation_pending`).
- No proprietary NVIDIA recovery images, Enterprise ISOs, `.deb` binaries, firmware capsules, keys, or tokens are included.
- No experimental DAYSTROM OS Labs features, kernel customizations, Positronic Network, OLMo, or Project TRON code are included.
