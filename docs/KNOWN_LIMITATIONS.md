# Known Limitations and Outstanding Dependencies (Baseline v0.0.1)

## 1. Hardware Validation Limitations

- **No Physical NVIDIA Hardware Attached During Phase 1:** Phase 1 initialization ran on an Ubuntu 24.04.5 LTS `amd64` development environment without physical NVIDIA GB10, GB300, RTX PRO 6000 Blackwell, or ConnectX-7/8 hardware. Consequently, all GPU driver, CUDA, cuDNN, NCCL, TensorRT, DCGM, RDMA, power, thermal, and firmware entries remain accurately marked `hardware_validation_pending` or `inspected` (metadata-verified).
- **Apple Silicon VM Restrictions:** NVIDIA drivers and CUDA cannot run inside Apple Silicon ARM64 VMs.
- **DGX Spark GPU Passthrough:** Officially unsupported by NVIDIA (`docs.nvidia.com/dgx/dgx-spark/support.html`).

## 2. Documented Upstream Platform Quirks (DGX Spark GB10)

- **`nvidia-smi` Memory Reporting:** Displays `Memory-Usage: Not Supported` because the integrated Blackwell GPU shares unified system DRAM (UMA) with the CPU.
- **UMA Allocatable Memory (`cudaMemGetInfo`):** Does not account for reclaimable DRAM via SWAP; applications should inspect `/proc/meminfo` (`MemAvailable` + `SwapFree`).
- **No `doca-ofed` or `nvidia-fabricmanager`:** DGX Spark uses Ubuntu Inbox OFED `50.0-2` and has no NVSwitch fabric.
- **HDMI Deep Sleep:** Attached HDMI monitors may fail to wake from extended deep sleep via keyboard/mouse; press the physical monitor button.
- **Power Supply Sensitivity:** Requires the supplied 240W USB-PD adapter.

## 3. Repository & Packaging Notes

- **Proprietary Checksums Not Directly Inspectable Without Portal Login:** Enterprise DGX OS 7 ISO MD5 hashes are sourced from NVIDIA's published Release Notes; DGX Spark FE recovery `.tar.gz` checksums are not embedded because the archive is downloaded directly from `developer.nvidia.com` per operator session.
- **Repository License Scope:** Original Baseline scripts, manifests, templates, and documentation are licensed under `Apache-2.0` (`LICENSE`), while all referenced upstream software (Ubuntu, Canonical, Linux, NVIDIA DGX OS/CUDA/DOCA, and third-party OSS) remains governed strictly by its own licenses (`THIRD_PARTY_NOTICES.md`, `licenses/COMPONENT_LICENSES.json`).
- **Outstanding External Dependencies:** Physical DGX Spark FE unit (primary), ConnectX-7 direct-attach/switch cables for multi-node NCCL/RDMA benchmarking, and AMD64 Blackwell workstation / DGX Station GB300 access for Phase 1B validation.
