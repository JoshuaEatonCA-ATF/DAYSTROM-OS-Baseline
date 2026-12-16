# DAYSTROM OS — Baseline Development Guide

## 1. Prerequisites

Development and repository validation require a Linux or macOS workstation (or an Ubuntu 24.04 LTS VM) with:

- `bash` (4.4+), `git`, `curl`, `jq`, `sha256sum`, `python3` (3.10+)
- Recommended linters: `shellcheck`, `yamllint`, `python3-yaml`, `gpg`

Verify your local host with:

```bash
./scripts/check-prerequisites.sh
```

## 2. Running Automated Validation Locally

Run the entire lightweight validation suite before committing changes:

```bash
./tests/run-all.sh
```

This executes:
1. `tests/test-structure.sh` — Directory layout, `VERSION`, Markdown headings, JSON/YAML/schema checks via `scripts/validate-repo.py`.
2. `tests/test-scripts.sh` — `bash -n`, `shellcheck`, `--help`/`--dry-run` smoke checks, deterministic checksum verification, and CPU/OS benchmark snapshot test.
3. `tests/test-manifests.py` — Checks all 4 platform manifests and benchmark templates for schema invariants and zero fabricated placeholder hashes/metrics.
4. `tests/test-security-hygiene.sh` — Verifies zero committed proprietary images, `.deb`/`.cab`/`.gpg`/`.key` files, secrets, or oversized artifacts.

## 3. Working with Scripts Safely

All operational scripts support `--dry-run` and non-destructive inspection:

- `./scripts/fetch-upstream-metadata.sh --dry-run` — Inspect official Ubuntu & NVIDIA metadata URLs before downloading to `./upstream-cache` (git-ignored).
- `./scripts/check-dependencies.sh --profile virtual-amd64` — Check APT package availability read-only.
- `./scripts/generate-inventory.sh --output inventories/local-host.json` — Export installed package inventory.
- `./scripts/setup-ubuntu-reference.sh --dry-run` — Preview generic Ubuntu 24.04 reference setup (`--apply` required to run `apt-get install`).
- `./scripts/prepare-nvidia-provisioning.sh --target dgx-spark --dry-run` — Generate non-destructive operator provisioning checklists.

## 4. Virtual Environment Development

See [`docs/VIRTUAL_ENVIRONMENTS.md`](docs/VIRTUAL_ENVIRONMENTS.md) for setting up `virtual-arm64` (including Apple Silicon macOS) and `virtual-amd64` Ubuntu 24.04.5 LTS instances. Remember that Apple Silicon VMs validate Linux userspace, `cloud-init`, and scripts only—never NVIDIA GPU drivers or CUDA.

## 5. Continuous Integration

- `.github/workflows/ci-validate.yml` runs on pushes and PRs (structure, ShellCheck, `yamllint`, manifests, licenses, Gitleaks secret scan).
- `.github/workflows/ci-ubuntu-smoke.yml` runs native Ubuntu 24.04 smoke checks on both `ubuntu-24.04` (AMD64) and `ubuntu-24.04-arm` (ARM64) GitHub runners.
- `.github/workflows/manual-metadata-refresh.yml` is manually triggered via `workflow_dispatch` to detect upstream Ubuntu/NVIDIA metadata drift.
