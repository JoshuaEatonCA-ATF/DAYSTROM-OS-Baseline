# DAYSTROM OS — Baseline Benchmarking Methodology

This framework defines the standardized benchmarking procedures used to capture objective baseline metrics on unmodified Ubuntu 24.04 LTS and NVIDIA DGX OS 7 systems. Future **DAYSTROM OS Labs** and production **DAYSTROM OS** builds will be evaluated against these exact baselines to measure overhead, regressions, and optimizations.

> **Integrity Rule:** Never publish hypothetical, estimated, or simulated measurements as verified results. Every metric in `benchmarks/templates/baseline-benchmark-result.template.json` defaults to `null` / `status: "not_measured"` until executed on real target hardware.

## Standardized Test Categories (17 Metrics)

| # | Category | Measurement Method / Tooling | Virtual VM Capable | Physical Hardware Required |
| --- | --- | --- | --- | --- |
| 1 | **Boot duration** | `systemd-analyze time` & `systemd-analyze blame` (firmware, loader, kernel, userspace) | Yes (OS/userspace only) | Yes (for UEFI/firmware stage) |
| 2 | **Idle memory consumption** | `/proc/meminfo` (`MemTotal`, `MemAvailable`, `Active`, `Slab`) 5 min post-boot | Yes | Yes (note DGX Spark UMA + Display Reserved Memory carveout) |
| 3 | **Idle CPU utilization** | `mpstat 1 30` (`sysstat`) average `%idle` / `%user` / `%sys` over 30s | Yes | Yes |
| 4 | **CPU computational throughput** | `sysbench cpu` / `stress-ng --cpu-method matrixprod` (single-core & all-core) | Yes (baseline VM ref) | Yes (GB10 20-core / Grace 72-core / x86_64) |
| 5 | **Memory bandwidth** | STREAM benchmark (`Triad` GB/s; compare against GB10 273 GB/s, GB300 396 GB/s CPU / 7.1 TB/s HBM3e) | Yes (indicative) | Yes |
| 6 | **Storage throughput** | `fio` sequential & random 4K read/write (`--direct=1`, non-destructive scratch file) | Yes | Yes (NVMe Gen4/Gen5/Gen6) |
| 7 | **Network throughput** | `iperf3` TCP/UDP single and multi-stream over 10 GbE / ConnectX-7 / ConnectX-8 | Yes (loopback/virtual) | Yes |
| 8 | **GPU utilization** | `nvidia-smi dmon` / `dcgmi dmon` during standardized workload | No | **Yes (NVIDIA GPU required)** |
| 9 | **GPU memory utilization** | `nvidia-smi` / `dcgmi` (discrete VRAM) or `/proc/meminfo` UMA helper (DGX Spark) | No | **Yes (NVIDIA GPU required)** |
| 10 | **CUDA computational performance** | CUDA Samples (`bandwidthTest`, `matrixMulCUBLAS`) + FP16/BF16/FP8/FP4 GEMM | No | **Yes (NVIDIA GPU required)** |
| 11 | **NCCL communication performance** | `nccl-tests` (`all_reduce_perf`, `all_gather_perf`) single-node & 2–3 node Spark ring | No | **Yes (NVIDIA GPU + ConnectX)** |
| 12 | **RDMA latency and bandwidth** | `perftest` (`ib_write_lat`, `ib_write_bw`, `ib_read_bw`) over RoCEv2 / InfiniBand | No | **Yes (ConnectX-7/8 NICs)** |
| 13 | **Power consumption** | `nvidia-smi --query-gpu=power.draw` + external AC wall meter (240W Spark supply) | No | **Yes (Physical hardware)** |
| 14 | **Thermal behaviour** | `/sys/class/thermal/thermal_zone*/temp` (`TSOC`, `TS0E`, `TS0P`, `TS1E`, `TS1P`, `TGPU`, `TUNC`), `nvidia-smi -q -d TEMPERATURE,PERFORMANCE` (thermal slowdown check) | No | **Yes (Physical hardware)** |
| 15 | **System stability** | 24-hour sustained mixed CPU/memory/GPU/network soak test (`dmesg` ECC/Xid/OOM audit) | Partial (CPU/mem only) | **Yes (Full soak)** |
| 16 | **Recovery behaviour** | Timed factory recovery or cloud-init reprovisioning + post-recovery verification | Yes (VM reprovision) | **Yes (Physical USB/BMC recovery)** |
| 17 | **Operating system overhead** | Differential comparison: stock Ubuntu/DGX OS vs. downstream DAYSTROM OS Labs/Prod | Yes | Yes |

## Running the Safe OS/CPU Baseline Collector

```bash
# Preview commands without collecting
./benchmarks/run-cpu-os-baseline.sh --dry-run

# Collect non-destructive OS/CPU/boot/idle metrics into a JSON file
./benchmarks/run-cpu-os-baseline.sh --output ./benchmarks/results/host-$(hostname).json
```

All GPU, CUDA, NCCL, RDMA, power, and thermal fields remain `"status": "hardware_validation_pending"` when executed on virtual or CPU-only hosts.
