# DAYSTROM OS — Baseline Hardware Compatibility Matrix

**Baseline Version:** `0.0.1`  
**Last Verified (UTC):** `2026-12-16`  

DAYSTROM OS Baseline strictly separates **CPU architecture compatibility**, **GPU / accelerator driver compatibility**, and **platform-specific firmware / networking support**. Passing Linux userspace checks on a CPU architecture does **not** imply GPU driver, CUDA, or firmware compatibility.

---

## 1. Platform Compatibility Matrix

| Target Platform | CPU Arch | Page Size / Kernel | GPU & Driver Support | Networking / RDMA | Firmware Mechanism | Validation Status (v0.0.1) |
| --- | --- | --- | --- | --- | --- | --- |
| **NVIDIA DGX Spark (GB10 Grace Blackwell)** *(Primary Reference)* | `arm64` (20-core: 10× Cortex-X925 + 10× Cortex-A725) | **4 KB** `linux-nvidia` (`7.0.0-1019`) | Integrated Blackwell GPU (128/64 GB UMA); R580 Canonical-signed `nvidia-open` (`580.178.04`), CUDA `13.0.3`, TensorRT `10.14.1` | 10 GbE + ConnectX-7 (2× QSFP), **Inbox OFED 50.0-2** (**NO `doca-ofed`**); Wi-Fi 7 / BT 5.4 | `fwupd` / LVFS + `nvidia-spark-mlnx-firmware-manager` (UEFI `1.111.17`, EC `3.13.7`, USB-PD `0.5.25`, TPM `7.516.1`, SoC `2.158.15`) | **Documented & Metadata Inspected**; runtime **Hardware Validation Pending** |
| **NVIDIA GB300 Grace Blackwell Ultra** (DGX Station GB300 / DGX GB300) | `arm64` (72-core Grace Neoverse V2) | **64 KB** `linux-nvidia-64k` (`7.0.0-1018-nvidia-64k` / `6.17+`) | Blackwell Ultra GPU (252 GB HBM3e + 496 GB LPDDR5X coherent via NVLink-C2C); R580+ `nvidia-open`, CUDA `13.0.3` / `13.1` | ConnectX-8 SuperNIC (up to 800 Gb/s), **NVIDIA DOCA-OFED**; dedicated BMC 1 GbE | BMC Redfish `UpdateService` + OEM-signed UEFI capsules | **Documented & Metadata Inspected**; runtime **Hardware Validation Pending** |
| **NVIDIA RTX PRO 6000 Blackwell** (Workstation / Server Edition) | `amd64` (or `arm64` host e.g. DGX Station add-in / Vera RTX PRO Server) | 4 KB `linux-generic` / HWE (or 64 KB on Grace/Vera host) | Discrete Blackwell GPU (GB202, 96 GB GDDR7 ECC, 24,064 CUDA cores); R575+/R580+ `nvidia-open`, CUDA 12.9/13.x | Host-dependent (Ethernet / optional ConnectX) | Host UEFI + NVIDIA vBIOS/firmware updates | **Documented**; runtime **Hardware Validation Pending** |
| **NVIDIA Vera Rubin** *(Future Unvalidated Target)* | `arm64` (NVIDIA Vera CPU) | **Unvalidated** (future Linux/DGX OS 8+ kernel expected) | NVIDIA Rubin GPU (HBM4 288 GB, NVLink 6, ConnectX-9, BlueField-4); software baseline **not yet validated** on Ubuntu 24.04 / DGX OS 7 | ConnectX-9 SuperNIC + BlueField-4 DPU | Rack-scale BMC / NVIDIA BaseOS (future) | **Future / Unvalidated Target** (out of scope for v0.0.1 runtime) |
| **Generic ARM64 Systems** | `arm64` (ARMv8/ARMv9 UEFI/ACPI) | 4 KB `linux-generic` (`6.8.0-139+`) or 64 KB (`arm64+largemem`) | CPU-only by default (discrete NVIDIA GPU requires SBSA CUDA repo if physically attached) | Generic Ethernet / optional RDMA (`rdma-core`) | Standard UEFI + `fwupd` / LVFS | **Manifest Inspected**; CI smoke-tested on GitHub ARM64 runners |
| **Generic AMD64 Systems** | `amd64` (`x86_64`) | 4 KB `linux-generic` (`6.8.0-139/149`) or `linux-generic-hwe-24.04` (`7.0.0-43`) | CPU-only by default (NVIDIA GPU requires `ubuntu2404/x86_64` CUDA repo if physically attached) | Generic Ethernet / optional RDMA (`rdma-core`) | Standard UEFI + `fwupd` / LVFS | **Verified** on Ubuntu 24.04.5 LTS AMD64 dev host & CI |
| **Virtual ARM64 Development Environments** (Apple Silicon / QEMU / KVM) | `arm64` (virtualized) | 4 KB `linux-image-virtual` (`6.8.0-155`) | **NO NVIDIA GPU / NO CUDA EXECUTION** | Virtual NIC (`virtio-net`); no hardware RDMA | Virtual UEFI (OVMF/AAVMF); no physical firmware flashing | **Supported** for Linux, APT, cloud-init, scripts, and CI validation |
| **Virtual AMD64 Development Environments** (KVM / QEMU / Cloud VMs) | `amd64` (virtualized) | 4 KB `linux-image-virtual` (`6.8.0-155`) | **NO NVIDIA GPU** (unless dedicated PCIe passthrough on physical GPU server) | Virtual NIC (`virtio-net`) | Virtual UEFI | **Verified** on Ubuntu 24.04.5 LTS AMD64 environment |

---

## 2. Critical Architectural Distinctions

1. **Founders Edition vs. OEM GB10 Systems:** Software versions in `manifests/dgx-spark/dgx-spark-gb10.json` apply specifically to the **NVIDIA DGX Spark Founders Edition**. Third-party OEM GB10 partner systems (e.g., Dell Pro Max with Grace Blackwell) use OEM-distributed recovery images, firmware, and update schedules.
2. **Enterprise DGX OS ISO vs. DGX Spark Recovery Archive:** Never attempt to flash the Enterprise DGX OS 7 ARM64 ISO (`DGXOS-7.6.0-*-arm64.iso`) onto a DGX Spark Founders Edition. DGX Spark FE uses a dedicated `.tar.gz` recovery archive from `developer.nvidia.com`.
3. **4 KB vs. 64 KB ARM64 Kernels:** DGX Spark uses the 4 KB `linux-nvidia` kernel (`7.0.0-1019`), whereas DGX GB200, DGX GB300, and DGX Station GB300 use the 64 KB `linux-nvidia-64k` kernel.
4. **Inbox OFED vs. DOCA-OFED:** DGX Spark uses Ubuntu Inbox OFED (`rdma-core 50.0-2`) and does **not** support `doca-ofed`. DGX Station GB300 and enterprise DGX B200/B300/GB200/GB300 systems require DOCA-OFED (`doca-bos8-latest-repo`).
5. **Apple Silicon Virtual Machines:** While Apple Silicon Macs natively virtualize ARM64 Linux (`virtual-arm64`), **NVIDIA GPU drivers and CUDA cannot execute inside an Apple Silicon VM**. Virtual environments strictly validate general Linux OS functionality, package resolution, `cloud-init`, scripts, and non-GPU services.
6. **DGX Spark Virtualization Limitation:** Per official NVIDIA Support documentation (`docs.nvidia.com/dgx/dgx-spark/support.html`), **GPU passthrough for virtualization environments is not supported** on DGX Spark.
7. **DGX Spark Unified Memory (UMA):** `nvidia-smi` reports `Memory-Usage: Not Supported` on DGX Spark because the integrated Blackwell GPU shares LPDDR5x system DRAM with the CPU. Developers must consult `/proc/meminfo` (`MemAvailable` + `SwapFree`) alongside `cudaMemGetInfo`.
