# DAYSTROM OS — Baseline Roadmap

`DAYSTROM-OS-Baseline` tracks unmodified upstream OS and hardware-enablement foundations for Project DAYSTROM. Experimental OS engineering happens exclusively in downstream repositories.

## Phase 1: Baseline Initialization (`v0.0.1` — Current)
- [x] Establish repository architecture, governance, and strict upstream integrity guardrails.
- [x] Catalogue verified Ubuntu 24.04.5 LTS (`amd64` & `arm64`) and NVIDIA DGX OS 7.6.0 / DGX Spark FE / DGX Station GB300 metadata and checksums.
- [x] Build machine-readable manifests, installation profiles, non-destructive scripts, benchmarking templates, security references, and multi-arch CI workflows.
- [ ] Maintainer review, approval, merge of `init/baseline-v0.0.1`, and tagging of `v0.0.1`.

## Phase 1B: Physical Hardware Validation (`v0.1.0` — Pending Hardware Access)
- [ ] Acquire physical NVIDIA DGX Spark Founders Edition (GB10) and capture verified host package inventory via `scripts/generate-inventory.sh`.
- [ ] Validate UEFI/EC/USB-PD/TPM/SoC firmware versions and `OEMDATA` `cloud-init` provisioning on physical hardware.
- [ ] Execute all 17 baseline benchmark categories (including CUDA, TensorRT, NCCL single/multi-node ring, ConnectX-7 Inbox OFED RDMA, power, and thermal zones) and record verified baseline measurements.
- [ ] Repeat physical validation on AMD64 workstation (RTX PRO 6000 Blackwell) and DGX Station GB300 as hardware becomes available.

## Ongoing Baseline Maintenance
- Track Ubuntu 24.04 LTS security updates and future point releases through May 2029.
- Track NVIDIA DGX OS 7.x minor/OTA releases on DGX Spark and DGX Station.
- Evaluate future migration path to **Ubuntu 26.04 LTS / NVIDIA DGX OS 8** and **NVIDIA Vera Rubin** once NVIDIA validates DGX Spark / GB300 / Rubin upgrade paths.

## Explicit Non-Goals for This Repository
The following belong strictly in future **DAYSTROM-OS-Labs** and **DAYSTROM-OS** repositories—never in Baseline:
- Custom Linux kernel forks or patches
- Positronic Network runtime or OLMo cognitive integration
- Project TRON security governance implementation
- Custom DAYSTROM boot branding or distribution re-spinning
