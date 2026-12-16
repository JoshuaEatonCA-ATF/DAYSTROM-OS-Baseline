# Contributing to DAYSTROM OS — Baseline

Thank you for contributing to **DAYSTROM OS — Baseline**, maintained by **EATUN** as part of **Project DAYSTROM**.

## Core Baseline Rules

1. **Preserve Upstream Integrity:** `DAYSTROM-OS-Baseline` is an unmodified reference platform. Do **not** submit custom kernel patches, DAYSTROM boot branding, experimental Labs features, Positronic Network code, OLMo integrations, or Project TRON implementations here.
2. **Never Fabricate Data:** Every package version, repository URL, cryptographic checksum, and benchmark measurement must be directly verified from official upstream sources or real hardware runs. Mark unverified hardware targets as `hardware_validation_pending`.
3. **Respect Licenses & Restricted Software:** Never commit proprietary NVIDIA recovery media, Enterprise ISOs, `.deb` archives, firmware binaries, signing keys, or credentials. Keep all upstream copyright and attribution notices intact.
4. **Safe, Idempotent Automation:** All scripts must use `set -euo pipefail`, pass `shellcheck`, support `--dry-run` where modifying state or downloading files, and avoid destructive disk/firmware/bootloader actions.

## Pull Request Workflow

1. Create a descriptive feature or update branch from `main` (never commit directly to `main`).
2. Update relevant catalogues (`upstream/`), manifests (`manifests/`), licenses (`licenses/`), and documentation.
3. Run `./tests/run-all.sh` locally and confirm all checks pass.
4. Open a pull request using `.github/PULL_REQUEST_TEMPLATE.md` and wait for maintainer review and green CI checks.
