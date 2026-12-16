# Upstream Update Policy

`DAYSTROM-OS-Baseline` tracks unmodified upstream releases from Canonical and NVIDIA on a controlled, auditable cadence.

## 1. Tracked Upstream Streams (v0.0.1)

- **Ubuntu 24.04 LTS (Noble Numbat):** Point releases (`24.04.5` and future point releases), `noble-security`, and `noble-updates` through standard support EOL (**31 May 2029**).
- **NVIDIA DGX OS 7:** Minor/OTA releases on the Ubuntu 24.04 base (`7.6.0` and subsequent 7.x maintenance releases).
- **NVIDIA CUDA / Driver R580 LTS Branch:** Tracked alongside DGX OS 7.6.0 (`580.178.04` / `580.196.11` LTS, CUDA `13.0.3`).

## 2. Evaluating Future Major Transitions

- **Ubuntu 26.04 LTS / NVIDIA DGX OS 8:** NVIDIA has introduced DGX OS 8 (based on Ubuntu 26.04) for select enterprise systems, with upgrades requiring DGX OS `7.6.0` first and currently unsupported on DGX GB200/GB300 as of December 2026. Baseline v0.0.x remains pinned to **Ubuntu 24.04 LTS / DGX OS 7** until NVIDIA formally qualifies DGX Spark and target Grace Blackwell platforms on DGX OS 8.
- **NVIDIA Vera Rubin:** Tracked as a future, unvalidated target in `HARDWARE.md` until official Linux/DGX OS software manifests and hardware become available.

## 3. Update Procedure

1. Trigger `.github/workflows/manual-metadata-refresh.yml` (or run `./scripts/fetch-upstream-metadata.sh` locally) to detect new Canonical `SHA256SUMS` or NVIDIA `InRelease` / `Packages` updates.
2. Open a dedicated update branch (`update/upstream-YYYY-MM`).
3. Update `upstream/`, `manifests/`, `packages/`, `UPSTREAM.md`, and `CHANGELOG.md` with verified versions, SHA-256 digests, and retrieval dates.
4. Run `./tests/run-all.sh` and validate via PR review before merging and tagging a new Baseline version.
