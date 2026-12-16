# DAYSTROM OS — Baseline Initialization Handover Report

**Prepared for:** Joshua Eaton (EATUN — Project DAYSTROM)  
**Target Repository:** `JoshuaEatonCA-ATF/DAYSTROM-OS-Baseline`  
**Repository URL:** <https://github.com/JoshuaEatonCA-ATF/DAYSTROM-OS-Baseline>  
**Initialization Branch:** `init/baseline-v0.0.1`  
**Milestone:** Baseline `v0.0.1` (Candidate — Awaiting Review & Merge)  
**Report Date (UTC):** `2026-12-16`  

---

## 1. Executive Summary

Phase 1 initialization of **DAYSTROM OS — Baseline (`v0.0.1`)** has been completed on dedicated branch `init/baseline-v0.0.1`. The repository establishes an unmodified, cryptographically verified, machine-readable upstream reference platform anchored on **Ubuntu 24.04.5 LTS (Noble Numbat)** and **NVIDIA DGX OS 7.6.0 / DGX Spark (GB10 Grace Blackwell)**, alongside full support for **AMD64** workstations/nodes, **DGX Station (GB300)**, and **virtual ARM64/AMD64** development environments.

All upstream software versions, repository endpoints, and SHA-256 checksums were directly verified from live official Canonical and NVIDIA sources on `2026-12-16`. Zero proprietary NVIDIA binaries, recovery archives, Enterprise ISOs, firmware blobs, credentials, or signing keys were committed. No unrelated repositories (`DAYSTROM-OS-Labs`, `DAYSTROM-OS`) were initialized, touched, or modified.

---

## 2. Repository Metadata, Branch, Commits & Pull Request

- **Repository:** `JoshuaEatonCA-ATF/DAYSTROM-OS-Baseline` (Visibility: `PUBLIC`)
- **Initial State Observed:** Empty repository (`0` commits, `0` branches, no existing files or naming conflicts)
- **Root Bootstrap Commit (`main`):** `65122d2` (`chore: initialize DAYSTROM-OS-Baseline repository root` — empty root commit required to allow opening a review PR against `main` without merging Baseline files prior to review)
- **Initialization Branch:** `init/baseline-v0.0.1`
- **Pull Request URL:** <https://github.com/JoshuaEatonCA-ATF/DAYSTROM-OS-Baseline/pull/1>
- **Commit Identifiers (`main..init/baseline-v0.0.1`):**
  - `65122d2` (`main`) — `chore: initialize DAYSTROM-OS-Baseline repository root`
  - `e2d157e` — `chore: initialize Baseline v0.0.1 governance, version, and core documentation`
  - `be005eb` — `feat(upstream): add verified Ubuntu 24.04.5 and NVIDIA DGX OS 7 catalogues, manifests, and licenses`
  - `a41f614` — `feat(provisioning): add platform profiles, APT/cloud-init templates, and reproducible scripts`
  - `b898d4a` — `feat(ci): add security framework, 17-category benchmark templates, tests, workflows, docs, and handover report`
  - *(plus final handover metadata update recording PR #1 URL)*

---

## 3. Work Status Classification

| Category | Status | Details |
| --- | --- | --- |
| Repository inspection, initialization branch, directory scaffold | **Completed** | Verified empty repo, created `init/baseline-v0.0.1`, populated all Section 8 directories with substantive files |
| Official Ubuntu 24.04.5 LTS & NVIDIA DGX OS 7.6.0 / Spark / Station verification | **Completed** | Directly inspected official Canonical `SHA256SUMS`, `.manifest`, `InRelease`, and NVIDIA BaseOS/CUDA `Packages` & docs |
| Machine-readable manifests (`arm64`, `amd64`, `dgx-spark`, `dgx-station`) + JSON Schema | **Completed** | All 4 manifests validated with strict provenance taxonomy and real SHA-256 digests |
| Installation profiles, APT/sysctl/security templates, cloud-init & OEMDATA examples | **Completed** | 5 profiles (`ubuntu`, `dgx-spark`, `dgx-station`, `virtual-arm64`, `virtual-amd64`) + provisioning templates |
| Reproducible acquisition, verification, inventory, and setup scripts | **Completed** | 8 scripts under `scripts/` + `benchmarks/run-cpu-os-baseline.sh`; all ShellCheck-clean and `--dry-run`-capable |
| Security framework, 17-category benchmark methodology & JSON templates | **Completed** | Preserves upstream protections; Project TRON boundary documented; zero fabricated benchmark numbers |
| Automated CI workflows & local validation suite | **Completed** | 3 SHA-pinned, least-privilege GitHub Actions workflows (including native AMD64 + ARM64 runners) + 5 local test scripts |
| Comprehensive root & `docs/` documentation + candidate v0.0.1 release notes | **Completed** | All required docs including `docs/REPRODUCING_THE_BASELINE.md` and `docs/RELEASE_v0.0.1_CANDIDATE.md` |
| Physical NVIDIA hardware validation (GB10, GB300, RTX PRO 6000, ConnectX RDMA) | **Deferred (Hardware Pending)** | No physical NVIDIA GPU/RDMA hardware available in Phase 1 devbox; accurately marked `hardware_validation_pending` |
| Formal EATUN `LICENSE` file for original Baseline scripts/docs | **Deferred (Owner Decision)** | Upstream notices and `licenses/COMPONENT_LICENSES.json` complete; awaiting EATUN license choice for original files |
| Merging PR to `main` & publishing official `v0.0.1` release | **Blocked / Awaiting Review** | Intentionally withheld per Phase 1 stopping rules until Joshua Eaton reviews and approves PR |

---

## 4. Repository Structure

Implemented cleanly per Section 8 with no meaningless placeholders:
- `.github/workflows/` (`ci-validate.yml`, `ci-ubuntu-smoke.yml`, `manual-metadata-refresh.yml`) + `PULL_REQUEST_TEMPLATE.md`
- `upstream/{ubuntu,linux,nvidia,third-party}/` — Verified upstream repositories, images, kernels, DGX OS 7, DGX Spark, DGX Station, and third-party catalogues
- `manifests/{schema,arm64,amd64,dgx-spark,dgx-station}/` — JSON Schema + 4 platform manifests
- `profiles/{ubuntu-reference,dgx-spark-reference,dgx-station-reference,virtual-arm64,virtual-amd64}/` — 5 architecture/platform profiles
- `packages/{core,compute,networking,development,monitoring}/` — Categorized packages with 4-way classification
- `sources/` — `UPSTREAM_SOURCES.json` & `README.md`
- `configurations/{apt,sysctl,security}/` — Read-only deb822 APT templates, sysctl reference, security controls YAML
- `provisioning/cloud-init/` — Virtual VM and DGX Spark `OEMDATA` examples + `README.md`
- `scripts/` — 8 reproducible operational & validation scripts
- `security/` — `SUPPLY_CHAIN.md`, `SECURE_BOOT_AND_TPM.md`, `RECOVERY_PROCEDURES.md`, `TRON_BOUNDARY.md`
- `benchmarks/` — `METHODOLOGY.md`, `run-cpu-os-baseline.sh`, JSON Schema & blank unmeasured result template
- `tests/` — `run-all.sh`, `test-structure.sh`, `test-scripts.sh`, `test-manifests.py`, `test-security-hygiene.sh`
- `licenses/` — `LICENSING_POLICY.md` & `COMPONENT_LICENSES.json`
- `docs/` — `REPRODUCING_THE_BASELINE.md`, `VIRTUAL_ENVIRONMENTS.md`, `PHYSICAL_HARDWARE_PROVISIONING.md`, `UPSTREAM_UPDATE_POLICY.md`, `KNOWN_LIMITATIONS.md`, `RELEASE_v0.0.1_CANDIDATE.md`
- `reports/` — `BASELINE-INITIALIZATION-REPORT.md`
- Root governance & docs: `VERSION`, `README.md`, `ARCHITECTURE.md`, `UPSTREAM.md`, `HARDWARE.md`, `DEVELOPMENT.md`, `SECURITY.md`, `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, `CHANGELOG.md`, `ROADMAP.md`

---

## 5. Acquired vs. Referenced Upstream Components

- **Directly Inspected / Acquired Metadata (not committed as binaries):**
  - Canonical `SHA256SUMS` & `.manifest` files for Ubuntu `24.04.5` AMD64/ARM64 Live Server ISOs and Noble `20261215` Cloud Images.
  - Live `InRelease` headers from `archive.ubuntu.com`, `ports.ubuntu.com`, `repo.download.nvidia.com/baseos/ubuntu/noble/{arm64,x86_64}`, and `developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/{sbsa,x86_64}`.
  - Live `Packages` / `Packages.gz` metadata and SHA-256 digests from NVIDIA BaseOS 7 (`arm64` & `x86_64`) and CUDA 24.04 (`sbsa` & `x86_64`), plus `dgx-repo-files.tgz` contents & SHA-256 digests.
  - Local Ubuntu `24.04.5 LTS` (`amd64`) `apt-cache` and `dpkg` package states.
- **Referenced Only (Proprietary / Restricted / Hardware-Bound — Never Committed):**
  - NVIDIA DGX Spark Founders Edition recovery `.tar.gz` archive (`developer.nvidia.com`).
  - NVIDIA Enterprise DGX OS 7.6.0 ISOs (MD5 digests documented from official Release Notes; distributed via NVIDIA Enterprise Support).
  - Third-party OEM GB10 and DGX Station GB300 recovery images and BMC/UEFI firmware capsules.
  - Proprietary NVIDIA `.deb` binaries (userspace GPU drivers, CUDA, cuDNN, TensorRT core, DOCA-OFED, NVSM) and GPG keyring binaries.
  - Multi-gigabyte upstream Git trees (Canonical Linux kernel, LLVM, etc.) referenced by official Git/Launchpad URLs.

---

## 6. Confirmed Software Versions (Retrieved `2026-12-16`)

| Component | Confirmed Version | Scope / Verification |
| --- | --- | --- |
| Ubuntu Base | `24.04.5 LTS` (Noble Numbat) | `inspected` / `installed_verified` |
| Ubuntu Generic Kernel | `6.8.0-139.139` (ISO) / `6.8.0-149.149` (updates) / `6.8.0-155.155` (cloudimg) | `inspected` |
| Ubuntu HWE Kernel | `7.0.0-43.43~24.04.1` (`linux-generic-hwe-24.04`) | `inspected` |
| NVIDIA DGX OS | `7.6.0` (ISO release `2026-09-14`) | `inspected` (`dgx-release 7.6.0`) |
| DGX Spark FE Canonical Kernel | `7.0.0-1019` (`linux-nvidia`, 4 KB page size; ISO `7.0.0-1018-nvidia`) | `documented` / `hardware_validation_pending` |
| DGX GB200/GB300/Station Kernel | `7.0.0-1018-nvidia-64k` (64 KB; Station Dev Guide also cites `6.17+`) | `documented` / `hardware_validation_pending` |
| NVIDIA GPU Driver (R580 LTS) | `580.178.04` (DGX OS 7.6.0 & Spark FE) · `580.196.11` (latest R580 repo) | `inspected` (APT SHA-256) / `hardware_validation_pending` |
| NVIDIA CUDA Toolkit | `13.0.3` (R580 / Spark FE) · `13.1` (DGX Station Dev Guide) · `13.5.1` (R620 repo) | `inspected` / `hardware_validation_pending` |
| NVIDIA TensorRT | `10.14.1` (`10.14.1.48-1+cuda13.0` on Spark FE) | `inspected` / `hardware_validation_pending` |
| NVIDIA cuDNN | `9.24.0` (DGX OS 7.6.0) · `9.29.0` (Dec 2026 repo) | `inspected` / `hardware_validation_pending` |
| NVIDIA NCCL | `2.31.2` (DGX OS 7.6.0) · `2.32.7` (Dec 2026 repo) · `2.30u1` (Spark ring notes) | `inspected` / `hardware_validation_pending` |
| NVIDIA Container Toolkit | `1.20.0` (ISO 7.6.0) · `1.20.2` (Dec 2026 repo) | `inspected` |
| Docker Engine / containerd | `docker-ce 5:29.6.2` · `containerd.io 2.2.5` (NVIDIA BaseOS) | `inspected` |
| DCGM / NVSM | DCGM `4.6.1` (`4.8.0` repo) · NVSM `26.06.03` | `inspected` / `hardware_validation_pending` |
| Networking Stack | DGX Spark: Inbox OFED `50.0-2` (`rdma-core 50.0-2ubuntu0.2`, NO `doca-ofed`) · GB300/Station: DOCA `3.2.3 LTS` (`3.6.1` repo) | `inspected` |
| DGX Spark FE Firmware | UEFI `1.111.17` · EC `3.13.7` · USB-PD `0.5.25` · TPM `7.516.1` · SoC `2.158.15` | `documented` / `hardware_validation_pending` |
| Core Userspace & Toolchains | `systemd 255.4`, `glibc 2.39`, `apt 2.8.4`, `dpkg 1.22.6`, `GRUB 2.12`, `cloud-init 26.1/26.2`, `fwupd 2.0.20`, `GCC 13.2/14`, `Clang/LLVM 18`, `CMake 3.28.3`, `Ninja 1.11.1`, `Python 3.12.3`, `Rust 1.75.0`, `Go 1.22`, `Git 2.43.0` | `inspected` / `installed_verified` |

---

## 7. Licensing Restrictions

- **Proprietary / Non-Redistributable:** NVIDIA DGX OS 7 ISOs, DGX Spark FE recovery `.tar.gz`, OEM GB10/GB300 images, userspace GPU drivers, GSP/UEFI/EC/TPM/SoC firmware, CUDA Toolkit, cuDNN, TensorRT core runtime, DOCA-OFED, NVSM, and DGX Spark system tools are governed by NVIDIA/OEM EULAs and are strictly excluded from Git.
- **Open-Source Copyleft & Permissive:** Linux kernel (`GPL-2.0-only`), GNU utilities (`GPL-3.0-or-later`), glibc/systemd/fwupd (`LGPL-2.1-or-later`), NVIDIA Open GPU Kernel Modules (`MIT OR GPL-2.0-only`), NCCL (`BSD-3-Clause`), NVIDIA Container Toolkit & DCGM (`Apache-2.0`), rdma-core (`GPL-2.0-only OR BSD-2-Clause`), UCX & Open MPI (`BSD-3-Clause`). All upstream notices are preserved in `THIRD_PARTY_NOTICES.md` and `licenses/COMPONENT_LICENSES.json`.

---

## 8. Implemented Scripts & Automated Workflows

### Scripts
1. `scripts/check-prerequisites.sh` — Read-only host OS/arch/tool/disk/GPU check (`--json` supported)
2. `scripts/fetch-upstream-metadata.sh` — Idempotent, `--dry-run` retrieval of official Ubuntu & NVIDIA metadata
3. `scripts/verify-checksums.sh` — SHA-256 and optional GPG signature verifier
4. `scripts/generate-inventory.sh` — Reproducible JSON host `dpkg`/kernel/driver inventory generator (`--dry-run`)
5. `scripts/check-dependencies.sh` — Read-only `apt-cache` availability checker for all 5 profiles
6. `scripts/setup-ubuntu-reference.sh` — Idempotent Ubuntu 24.04 reference installer (safe `--dry-run` default)
7. `scripts/prepare-nvidia-provisioning.sh` — Non-destructive DGX Spark / DGX Station staging & checklist generator (`--dry-run`)
8. `scripts/validate-repo.py` — Full structure, JSON, YAML, manifest schema, source, and license validator
9. `benchmarks/run-cpu-os-baseline.sh` — Non-destructive OS/CPU baseline collector (`--dry-run`)

### Automated Workflows (`.github/workflows/`)
1. `ci-validate.yml` — Structure, docs, `yamllint`, `bash -n`, ShellCheck, manifests, licenses, security hygiene, and Gitleaks secret scan (`ubuntu-24.04`, `permissions: contents: read`, SHA-pinned actions)
2. `ci-ubuntu-smoke.yml` — Native multi-architecture Ubuntu 24.04 smoke test on official `ubuntu-24.04` (AMD64) and `ubuntu-24.04-arm` (ARM64) runners
3. `manual-metadata-refresh.yml` — Manual (`workflow_dispatch`) upstream Ubuntu/NVIDIA endpoint reachability & ISO SHA-256 drift verification

---

## 9. Validation & Test Results

Executed locally on Ubuntu `24.04.5 LTS` (`x86_64`) development environment:
- **Successful Tests:**
  - `tests/test-structure.sh` (`scripts/validate-repo.py` + Markdown heading validation) — **PASS**
  - `tests/test-scripts.sh` (`bash -n`, `shellcheck 0.9.0`, all `--dry-run`/`--help` checks, SHA-256 fixture test, CPU/OS benchmark JSON test) — **PASS**
  - `tests/test-manifests.py` (4 platform manifests, DGX Spark exclusions, zero placeholder checksums, 17-category unmeasured benchmark template) — **PASS**
  - `tests/test-security-hygiene.sh` (zero forbidden binary/key files, secret scan, file size limits) — **PASS**
  - `yamllint` across all YAML files (`upstream/`, `profiles/`, `packages/`, `configurations/`, `.github/workflows/`) — **PASS**
  - `scripts/check-dependencies.sh --profile ubuntu-reference` & `virtual-amd64` — **PASS**
- **Failed Tests:** None (`0` failures).
- **Hardware-Dependent Tests (Deferred):** All GPU driver, CUDA, cuDNN, TensorRT, NCCL, ConnectX-7/8 RDMA, power, thermal, UEFI/EC/TPM firmware, and physical recovery tests are deferred pending physical hardware access.

---

## 10. Outstanding Dependencies, Unverified Assumptions & Storage

- **Outstanding Dependencies:**
  - Physical NVIDIA DGX Spark Founders Edition (GB10) unit for Phase 1B validation.
  - Physical DGX Station GB300 and/or AMD64 Blackwell workstation (RTX PRO 6000 Blackwell) for secondary hardware validation.
  - Maintainer selection of formal EATUN `LICENSE` file for original Baseline scripts and documentation.
- **Unverified Assumptions (Explicitly Tracked):**
  - Runtime behavior of `linux-nvidia` (`7.0.0-1019`) and `nvidia-driver-580-open` (`580.178.04`) on physical GB10 hardware is documented/metadata-verified only until tested on-device.
  - OEM GB10 partner systems (e.g., Dell Pro Max with Grace Blackwell) are assumed to diverge from Founders Edition recovery and firmware timelines and must be validated individually per vendor.
  - Future NVIDIA Vera Rubin software stack requirements are unvalidated and explicitly deferred.
- **Estimated Repository Storage Requirements:**
  - Git repository footprint (documentation, manifests, YAML/JSON catalogues, scripts, tests, workflows): **~620 KiB** (`< 1 MiB` working tree), ensuring fast clones and minimal storage overhead.
  - External operator storage (outside Git) if caching local media: Ubuntu ISO (`~3.6–5.8 GB` each), Cloud QCOW2 (`~580 MB` each), DGX Spark FE recovery `.tar.gz` (requires `>= 16 GB` USB flash drive), optional partial LVFS mirror (`~50 MB`), optional full LVFS mirror (`~300 GB`).

---

## 11. Recommended Next Steps (Awaiting Joshua Eaton's Review)

1. Review the Pull Request from `init/baseline-v0.0.1` into `main` and confirm all GitHub Actions checks (`Baseline Validation CI` and `Ubuntu 24.04 Multi-Arch Smoke Test` on AMD64 & ARM64) pass cleanly.
2. Select and add EATUN's preferred top-level `LICENSE` file for original Baseline scripts/documentation if desired.
3. Configure branch protection rules on `main` (require PR review and green CI checks).
4. Merge the PR and publish the official `v0.0.1` GitHub Release using `docs/RELEASE_v0.0.1_CANDIDATE.md`.
5. Only after Baseline `v0.0.1` review and explicit authorization: proceed to Phase 1B (physical DGX Spark validation & benchmarking) or subsequent Daystrom OS Labs initialization.
