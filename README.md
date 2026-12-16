# DAYSTROM OS — Baseline

**Organization:** EATUN  
**Project:** Project DAYSTROM  
**Component:** DAYSTROM OS — Upstream Reference Platform  
**Version:** `0.0.1` (Phase 1 Baseline Initialization)  

> Developed and maintained as part of **Project DAYSTROM** by **EATUN**.  
> `DAYSTROM-OS-Baseline` preserves an unmodified, objective, and reproducible upstream reference implementation built on **Ubuntu 24.04 LTS (Noble Numbat)** and the **NVIDIA DGX OS 7 / DGX Spark** software ecosystem.

---

## Purpose and Three-Repository Architecture

Project DAYSTROM is a long-term research and engineering initiative building a distributed artificial cognition architecture (**the Positronic Network**). DAYSTROM OS is organized into three strictly separated repositories:

1. **`DAYSTROM-OS-Baseline` (this repository):** Unmodified, reproducible upstream reference platform, manifests, acquisition scripts, security controls, and baseline benchmarking suite. **Never an experimental fork.**
2. **`DAYSTROM-OS-Labs`:** Experimental OS research, kernel tuning, and Positronic Network / AI platform prototyping *(out of scope for Phase 1)*.
3. **`DAYSTROM-OS`:** Validated production operating system *(out of scope for Phase 1)*.

Baseline exists so that every future modification in Labs or Production can be traced back to verified upstream provenance and quantitatively benchmarked against the unmodified platform.

---

## Upstream Foundation (Verified 2026-12-16)

| Component | Verified Version | Platform Scope |
| --- | --- | --- |
| **Ubuntu Linux Base** | `24.04.5 LTS` (Noble Numbat) | `arm64` and `amd64` |
| **Primary Reference Hardware** | **NVIDIA DGX Spark Founders Edition** (GB10 Grace Blackwell) | `arm64` (20-core, 128/64 GB UMA) |
| **NVIDIA DGX OS** | `7.6.0` | DGX Spark FE & Enterprise DGX OS 7 |
| **Canonical NVIDIA Kernel (Spark)** | `7.0.0-1019` (`linux-nvidia`, 4 KB page size) | DGX Spark FE (`arm64`) |
| **Canonical NVIDIA Kernel (GBx00/Station)** | `7.0.0-1018-nvidia-64k` (`linux-nvidia-64k`, 64 KB) | DGX Station GB300 / GB200 / GB300 |
| **Ubuntu Generic Kernel** | `6.8.0-139.139` (ISO) / `6.8.0-149.149` (updates) | Generic `amd64` & `arm64`, x86_64 DGX |
| **NVIDIA GPU Driver** | `580.178.04` (Open GPU Kernel Modules, Canonical-signed on Spark) | R580 LTS (`580.196.11` latest repo) |
| **NVIDIA CUDA Toolkit** | `13.0.3` (R580) / `13.1` (DGX Station Dev Guide) | `arm64` (SBSA) & `amd64` |
| **NVIDIA TensorRT / cuDNN / NCCL** | TensorRT `10.14.1` · cuDNN `9.24.0` · NCCL `2.31.2` / `2.30u1` | DGX OS `7.6.0` / Spark FE |
| **Networking** | Inbox OFED `50.0-2` on DGX Spark (**no `doca-ofed`**); DOCA-OFED `3.2.3 LTS` on GB300/Station | Platform-specific |

> **Important:** All Ubuntu, Canonical, GNU, Linux, and NVIDIA copyright notices, package names, and OS identities remain unmodified in Baseline. Proprietary NVIDIA recovery archives, Enterprise ISOs, `.deb` binaries, firmware capsules, keys, and credentials are **never** committed to this repository.

---

## Repository Structure

```text
DAYSTROM-OS-Baseline/
├── .github/workflows/   # Least-privilege, SHA-pinned validation & multi-arch smoke CI
├── upstream/            # Verified Ubuntu, Linux kernel, NVIDIA, and third-party catalogues
├── manifests/           # Machine-readable JSON manifests + schema (arm64, amd64, dgx-spark, dgx-station)
├── profiles/            # Architecture & platform profiles (ubuntu, dgx-spark, dgx-station, virtual-arm64/amd64)
├── packages/            # Categorized package inventories (core, compute, networking, development, monitoring)
├── sources/             # Full upstream provenance & source acquisition policy
├── configurations/      # Read-only APT deb822, sysctl, and security control reference templates
├── provisioning/        # cloud-init examples (virtual VMs & DGX Spark FAT32 OEMDATA)
├── scripts/             # Idempotent, --dry-run-capable acquisition, verification & inventory scripts
├── security/            # Supply-chain, Secure Boot/TPM, recovery, and Project TRON boundary docs
├── benchmarks/          # 17-category standardized benchmarking methodology & JSON result templates
├── tests/               # Lightweight structure, ShellCheck, manifest provenance, and hygiene tests
├── licenses/            # Licensing policy and machine-readable component license inventory
├── docs/                # Reproducibility, virtual env, physical provisioning, update policy & limitations
└── reports/             # Baseline initialization handover report
```

---

## Quick Start

```bash
# 1. Inspect local host prerequisites (read-only)
./scripts/check-prerequisites.sh

# 2. Run all lightweight repository validation tests
./tests/run-all.sh

# 3. Preview official upstream metadata retrieval (dry-run)
./scripts/fetch-upstream-metadata.sh --dry-run

# 4. Preview generic Ubuntu 24.04 reference setup (safe dry-run default)
./scripts/setup-ubuntu-reference.sh --dry-run

# 5. Prepare a non-destructive NVIDIA DGX Spark provisioning staging checklist
./scripts/prepare-nvidia-provisioning.sh --target dgx-spark --dry-run
```

---

## Key Documentation

- [`ARCHITECTURE.md`](ARCHITECTURE.md) — Three-repository design and upstream platform architecture
- [`UPSTREAM.md`](UPSTREAM.md) — Verified upstream sources, versions, and retrieval records
- [`HARDWARE.md`](HARDWARE.md) — Hardware & virtual environment compatibility matrix
- [`docs/REPRODUCING_THE_BASELINE.md`](docs/REPRODUCING_THE_BASELINE.md) — Reproducing the reference environment without proprietary binaries in GitHub
- [`DEVELOPMENT.md`](DEVELOPMENT.md) — Development workflow, testing, and CI guide
- [`SECURITY.md`](SECURITY.md) — Baseline security controls, integrity verification, and Project TRON boundary
- [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md) — Upstream copyright and trademark attributions
- [`reports/BASELINE-INITIALIZATION-REPORT.md`](reports/BASELINE-INITIALIZATION-REPORT.md) — Phase 1 handover report
