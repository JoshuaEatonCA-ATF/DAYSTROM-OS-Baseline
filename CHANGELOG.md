# Changelog

All notable changes to **DAYSTROM OS — Baseline** are documented in this file.

## [0.0.1] - 2026-12-16 (Candidate Baseline Initialization)

### Added
- Initialized repository directory architecture and governance files (`VERSION`, `README.md`, `ARCHITECTURE.md`, `UPSTREAM.md`, `HARDWARE.md`, `DEVELOPMENT.md`, `SECURITY.md`, `CONTRIBUTING.md`, `THIRD_PARTY_NOTICES.md`, `ROADMAP.md`).
- Catalogued verified upstream references retrieved `2026-12-16` for **Ubuntu 24.04.5 LTS (Noble Numbat)** (`amd64` & `arm64` ISOs and `20261215` cloud images) and **NVIDIA DGX OS 7.6.0 / DGX Spark Founders Edition / DGX Station GB300**.
- Added machine-readable JSON manifests (`manifests/{arm64,amd64,dgx-spark,dgx-station}/`) validated against `manifests/schema/manifest.schema.json` with verified SHA-256 checksums and explicit verification statuses.
- Categorized packages across `core`, `compute`, `networking`, `development`, and `monitoring`, distinguishing `platform_default`, `officially_supported_optional`, `daystrom_future_candidate`, and `incompatible_or_unverified`.
- Authored five reference profiles (`ubuntu-reference`, `dgx-spark-reference`, `dgx-station-reference`, `virtual-arm64`, `virtual-amd64`), APT deb822 templates, and `cloud-init` / DGX Spark `OEMDATA` provisioning examples.
- Implemented idempotent, `--dry-run`-capable scripts for prerequisite checks, upstream metadata retrieval, SHA-256/GPG verification, host inventory generation, dependency checking, Ubuntu reference setup, NVIDIA provisioning staging, and repository validation.
- Established baseline security documentation (`security/`), hardware compatibility matrix (`HARDWARE.md`), 17-category benchmarking framework (`benchmarks/`), and automated CI workflows (`.github/workflows/`) pinned to verified GitHub Action commit SHAs.
- Produced Phase 1 handover report (`reports/BASELINE-INITIALIZATION-REPORT.md`) and candidate release notes (`docs/RELEASE_v0.0.1_CANDIDATE.md`).
