# Upstream Reference Sources and Verified Versions

**Initialization Retrieval Date (UTC):** `2026-12-16`  
**Target OS Foundation:** Ubuntu 24.04 LTS (Noble Numbat) + NVIDIA DGX OS 7 / DGX Spark  

Every version number, repository URL, and cryptographic digest recorded in `DAYSTROM-OS-Baseline` was verified directly from official Canonical and NVIDIA portals on **2026-12-16**.

---

## 1. Official Ubuntu 24.04 LTS Resources

| Resource | Official URL | Verified State (2026-12-16) |
| --- | --- | --- |
| Ubuntu 24.04 AMD64 Releases | <https://releases.ubuntu.com/24.04/> | Latest point release: **24.04.5 LTS** (Server ISO `2026-09-09`, Desktop `24.04.5.1` `2026-09-14`) |
| Ubuntu 24.04 ARM64 Releases | <https://cdimage.ubuntu.com/releases/24.04/release/> | Latest point release: **24.04.5 LTS** (`live-server-arm64`, `live-server-arm64+largemem`, `desktop-arm64`) |
| Ubuntu Noble Cloud Images | <https://cloud-images.ubuntu.com/noble/current/> | Daily build `20261215` (QCOW2 UEFI/GPT & tar.gz for `amd64` and `arm64`) |
| Ubuntu AMD64 APT Archive | <https://archive.ubuntu.com/ubuntu/> | `noble`, `noble-updates`, `noble-backports`, `noble-security` (`InRelease` `2026-12-16 05:29 UTC`) |
| Ubuntu ARM64 Ports Archive | <https://ports.ubuntu.com/ubuntu-ports/> | `noble`, `noble-updates`, `noble-backports`, `noble-security` (`InRelease` `2026-12-16 05:29 UTC`) |
| Ubuntu 24.04 Release Notes | <https://documentation.ubuntu.com/release-notes/24.04/> | Standard security maintenance through **31 May 2029** (Ubuntu Pro: 10y, Legacy: 12y) |
| Canonical Kernel Git (Noble) | <https://git.launchpad.net/~ubuntu-kernel/ubuntu/+source/linux/+git/noble> | GA 6.8 & HWE 7.0 trees |
| Canonical NVIDIA Kernel Git | <https://git.launchpad.net/~canonical-kernel/ubuntu/+source/linux-nvidia/+git/noble> | `linux-nvidia` (4 KB Spark) & `linux-nvidia-64k` (GB200/GB300) |

---

## 2. Official NVIDIA DGX & Spark Resources

| Resource | Official URL | Docs Last Updated |
| --- | --- | --- |
| DGX Spark User Guide | <https://docs.nvidia.com/dgx/dgx-spark/> | `2026-12-10` |
| DGX Spark — DGX OS Overview | <https://docs.nvidia.com/dgx/dgx-spark/dgx-os.html> | `2026-12-10` |
| DGX Spark Release Notes | <https://docs.nvidia.com/dgx/dgx-spark/release-notes.html> | `2026-12-10` |
| DGX Spark System Recovery | <https://docs.nvidia.com/dgx/dgx-spark/system-recovery.html> | `2026-12-10` |
| DGX Spark Custom Install (`cloud-init`) | <https://docs.nvidia.com/dgx/dgx-spark/enterprise-custom-install.html> | `2026-11-25` |
| DGX Spark Hardware Overview | <https://docs.nvidia.com/dgx/dgx-spark/hardware.html> | `2026-12-10` |
| DGX Spark Known Issues | <https://docs.nvidia.com/dgx/dgx-spark/known-issues.html> | `2026-12-10` |
| DGX Spark Porting Guide | <https://docs.nvidia.com/dgx/dgx-spark-porting-guide/> | `2026-11-16` |
| DGX OS 7 User Guide | <https://docs.nvidia.com/dgx/dgx-os-7-user-guide/> | `2026-12-09` |
| DGX OS 7 Release Notes | <https://docs.nvidia.com/dgx/dgx-os-7-user-guide/release_notes.html> | `2026-12-09` |
| DGX OS 7 Customizing Ubuntu Install | <https://docs.nvidia.com/dgx/dgx-os-7-user-guide/installing_on_ubuntu.html> | `2026-12-09` |
| DGX Software Stack Installation Guide *(legacy Ubuntu 20.04 reference)* | <https://docs.nvidia.com/dgx/dgx-software-stack-installation-guide/> | Legacy reference (superseded by DGX OS 7 guide for 24.04) |
| DGX Station GB300 Development Guide | <https://docs.nvidia.com/dgx/dgx-station-development-guide/latest/overview.html> | `2026-11-16` |
| NVIDIA BaseOS 7 APT (ARM64) | <https://repo.download.nvidia.com/baseos/ubuntu/noble/arm64/> | Live `InRelease` inspected `2026-12-16` |
| NVIDIA BaseOS 7 APT (x86_64) | <https://repo.download.nvidia.com/baseos/ubuntu/noble/x86_64/> | Live `InRelease` inspected `2026-12-16` |
| NVIDIA CUDA APT (Ubuntu 24.04 SBSA) | <https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/sbsa/> | Live `InRelease` (`2026-12-15`) inspected `2026-12-16` |
| NVIDIA CUDA APT (Ubuntu 24.04 x86_64) | <https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2404/x86_64/> | Live `InRelease` (`2026-12-15`) inspected `2026-12-16` |
| NVIDIA DOCA BaseOS APT | <https://linux.mellanox.com/public/repo/doca/baseos8-latest/ubuntu24.04/> | Inspected via `dgx-repo-files.tgz` (excluded on DGX Spark) |

---

## 3. Verification Status Taxonomy

All manifests under `manifests/` use four strict verification states:

- **`documented`:** Confirmed from official Canonical or NVIDIA release documentation without directly inspecting package archives.
- **`inspected`:** Directly retrieved and parsed from live official `SHA256SUMS`, `InRelease`, `.manifest`, or APT `Packages` indices on `2026-12-16`.
- **`installed_verified`:** Directly verified as installed on a live Ubuntu 24.04.5 LTS system (`dpkg-query` / `apt-cache`).
- **`hardware_validation_pending`:** Requires physical NVIDIA GPU / GB10 / GB300 / ConnectX hardware for runtime validation (deferred until hardware access).

See `upstream/` and `manifests/` for full machine-readable catalogues and SHA-256 digests.
