# DAYSTROM OS — Baseline Architecture

## 1. Three-Repository Operating System Lifecycle

```text
+-----------------------------------+
|      Upstream Ecosystems          |
|  Ubuntu 24.04 LTS · NVIDIA DGX OS |
+-----------------+-----------------+
                  |  Unmodified reference tracking,
                  |  manifests, provenance & benchmarks
                  v
+-----------------------------------+
|      DAYSTROM-OS-Baseline         |  <-- THIS REPOSITORY (Phase 1, v0.0.1)
|  Objective Reference Platform     |      No kernel patches, no branding changes,
|  (ARM64 GB10 / GB300 / AMD64)     |      no Positronic Network, no OLMo, no TRON
+-----------------+-----------------+
                  |  Differential comparison &
                  |  controlled upstream rebasing
                  v
+-----------------------------------+
|        DAYSTROM-OS-Labs           |  <-- Experimental R&D (Future Phase)
|  Kernel / AI / Positronic / TRON  |
+-----------------+-----------------+
                  |  Validation against Baseline
                  |  benchmarks & security gates
                  v
+-----------------------------------+
|           DAYSTROM-OS             |  <-- Validated Production OS (Future Phase)
+-----------------------------------+
```

## 2. Layered Reference Software Architecture

1. **Hardware & Firmware Layer (Platform-Specific):**
   - **DGX Spark (GB10):** ARM64 20-core SoC, integrated Blackwell GPU with 128/64 GB LPDDR5x UMA, ConnectX-7, UEFI + EC + USB-PD + TPM + SoC firmware managed via `fwupd`/LVFS.
   - **DGX Station (GB300):** ARM64 72-core Grace Neoverse V2 + Blackwell Ultra GPU (496 GB LPDDR5X + 252 GB HBM3e coherent over NVLink-C2C), ConnectX-8, BMC Redfish firmware.
   - **AMD64 Workstations / Virtual Nodes:** Generic UEFI/ACPI x86_64 or virtualized ARM64/AMD64 hosts.
2. **Linux Kernel Layer (Unmodified Upstream Canonical):**
   - `linux-nvidia` (`7.0.0-1019`, 4 KB page size) on DGX Spark GB10.
   - `linux-nvidia-64k` (`7.0.0-1018-nvidia-64k`, 64 KB page size) on DGX GB200/GB300 and DGX Station GB300.
   - `linux-generic` (`6.8.0-139+`) / `linux-image-virtual` on generic Ubuntu 24.04.5 LTS and x86_64 DGX systems.
3. **Base Operating System Layer:**
   - Unmodified Ubuntu 24.04.5 LTS (`systemd 255.4`, `glibc 2.39`, `apt 2.8.x`, `dpkg 1.22.6`, `GRUB 2.12`, `Netplan 1.1.2`, `cloud-init 26.x`, `AppArmor 4.0.1`).
4. **NVIDIA Compute & Container Stack:**
   - NVIDIA Open GPU Kernel Modules (`580.178.04`, Canonical-signed on Spark), CUDA Toolkit (`13.0.3` / `13.1`), cuDNN, NCCL, TensorRT, DCGM, Docker CE (`29.6.2`), and NVIDIA Container Toolkit (`1.20.0`).
5. **Networking & Distributed Fabric:**
   - Strictly separated by platform: **Ubuntu Inbox OFED `50.0-2`** on DGX Spark (ConnectX-7; no `doca-ofed`) vs. **NVIDIA DOCA-OFED** on DGX Station GB300 (ConnectX-8) and datacenter DGX nodes.
6. **Classification Separation:**
   - Every component in `packages/` and `manifests/` is explicitly classified as `platform_default`, `officially_supported_optional`, `daystrom_future_candidate`, or `incompatible_or_unverified`. Optional future DAYSTROM components (Prometheus, OpenTelemetry, Rust, Go, NVIDIA GPU Operator) are documented for planning without contaminating the pristine upstream baseline.

## 3. Architectural Non-Goals (Phase 1)

- No custom Linux kernel builds or out-of-tree patches.
- No custom boot branding, Plymouth themes, or renamed upstream binaries.
- No Positronic Network runtime, OLMo model integration, or Project TRON security daemons.
- No redistribution of proprietary NVIDIA software or firmware binaries.
