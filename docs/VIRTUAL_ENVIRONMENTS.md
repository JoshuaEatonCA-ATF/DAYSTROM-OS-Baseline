# Virtual Environment Setup (`virtual-arm64` & `virtual-amd64`)

Virtual environments allow DAYSTROM developers to validate general Ubuntu 24.04.5 LTS functionality, `cloud-init` provisioning, APT package resolution, shell scripts, build toolchains, and platform-independent services before deploying to physical NVIDIA hardware.

## Important Virtualization Boundaries

- **Apple Silicon Macs (`virtual-arm64`):** Apple Silicon hardware natively virtualizes ARM64 Ubuntu 24.04 LTS at high speed (via UTM, Multipass, Lima, OrbStack, or QEMU). However, **NVIDIA GPU drivers and CUDA CANNOT execute inside an Apple Silicon virtual machine.**
- **DGX Spark Host Virtualization:** Per NVIDIA Support documentation, **GPU passthrough for virtualization environments is not supported** on DGX Spark.
- **Validation Scope:** Virtual environments validate CPU-only Linux behavior. All GPU, CUDA, cuDNN, NCCL, TensorRT, ConnectX RDMA, power, and firmware tests MUST remain marked `hardware_validation_pending`.

## Quick Setup with Multipass (ARM64 Apple Silicon or AMD64 Linux)

1. Copy [`provisioning/cloud-init/virtual-ubuntu-user-data.yaml.example`](../provisioning/cloud-init/virtual-ubuntu-user-data.yaml.example) to a local temporary file and insert your SSH public key.
2. Launch an unmodified Ubuntu 24.04 LTS instance:
   ```bash
   multipass launch 24.04 \
     --name daystrom-baseline \
     --cpus 4 --memory 8G --disk 40G \
     --cloud-init ./local-user-data.yaml
   ```
3. Inside the VM, clone `DAYSTROM-OS-Baseline` and run:
   ```bash
   ./scripts/check-prerequisites.sh
   ./tests/run-all.sh
   ./scripts/check-dependencies.sh --profile virtual-arm64   # or virtual-amd64
   ```

## Quick Setup with QEMU / KVM (Cloud Image QCOW2)

1. Download `noble-server-cloudimg-arm64.img` or `noble-server-cloudimg-amd64.img` from `https://cloud-images.ubuntu.com/noble/current/`.
2. Verify the SHA-256 digest with `./scripts/verify-checksums.sh` against `upstream/ubuntu/images.yaml`.
3. Create a NoCloud seed ISO (`cloud-localds seed.iso local-user-data.yaml`) and boot using QEMU with `virtio-net` and UEFI firmware (`AAVMF` for ARM64, `OVMF` for AMD64).
