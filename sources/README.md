# Upstream Source Acquisition Policy

This directory documents how `DAYSTROM-OS-Baseline` tracks and acquires upstream source code without bloating Git history or violating proprietary software licenses.

## Acquisition Principles

1. **No Vendoring of Giant Monorepos:** Multi-gigabyte repositories (such as the Linux kernel, LLVM, or full Ubuntu archive mirrors) are **not** copied into this Git repository.
2. **Reproducible Source Retrieval:** Open-source components packaged in Ubuntu 24.04 LTS are reproducibly retrievable on demand using Canonical's signed source archives (`apt-get source <package>`) or official Launchpad/upstream Git repositories documented in [`UPSTREAM_SOURCES.json`](UPSTREAM_SOURCES.json).
3. **Strict Proprietary Boundary:** Proprietary NVIDIA recovery archives (`.tar.gz`), Enterprise DGX OS ISOs, `.deb` binaries, firmware capsules (`.cab`/`.cap`), GPG keyrings, tokens, and credentials are **never** committed to Git. Instead, official portal URLs, package identifiers, checksums, and verification commands are recorded in `manifests/` and `upstream/`.

## Retrieving Open-Source Package Sources (Ubuntu 24.04 LTS)

On an Ubuntu 24.04 LTS host with `deb-src` enabled in `/etc/apt/sources.list.d/ubuntu.sources`:

```bash
# Example: retrieve unmodified Canonical source for systemd, rdma-core, or linux
mkdir -p ./upstream-src
cd ./upstream-src
apt-get source systemd
apt-get source rdma-core
```

For Canonical kernel Git sources:

```bash
# Ubuntu 24.04 GA 6.8 kernel
git clone --depth=1 https://git.launchpad.net/~ubuntu-kernel/ubuntu/+source/linux/+git/noble

# Canonical NVIDIA ARM64 kernel (DGX Spark 4K / GB200 & GB300 64K)
git clone --depth=1 https://git.launchpad.net/~canonical-kernel/ubuntu/+source/linux-nvidia/+git/noble

# NVIDIA Open GPU Kernel Modules (MIT/GPL-2.0 dual-licensed)
git clone --depth=1 --branch 580.178.04 https://github.com/NVIDIA/open-gpu-kernel-modules.git
```

## Automated Metadata Retrieval

Use `scripts/fetch-upstream-metadata.sh --dry-run` (and without `--dry-run` when ready) to retrieve official `SHA256SUMS`, `InRelease`, and `.manifest` files into a git-ignored local directory for cryptographic verification.
