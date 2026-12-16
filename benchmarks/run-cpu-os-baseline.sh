#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: run-cpu-os-baseline.sh
# Purpose: Safely collect non-destructive host metadata and lightweight OS baseline metrics
#          (boot time if systemd available, idle memory snapshot, CPU count/model) into the
#          standardized JSON template format. Marks GPU/RDMA/power/thermal tests pending when absent.
# Safety: Read-only; supports --dry-run; never stresses hardware destructively or fabricates data.

set -euo pipefail

DRY_RUN=false
OUT_FILE=""

usage() {
  cat <<'EOF'
Usage: run-cpu-os-baseline.sh [--output FILE] [--dry-run] [--help]

Collects safe, non-destructive OS/host baseline telemetry into a machine-readable JSON report.
GPU, CUDA, NCCL, RDMA, power, and physical thermal benchmarks remain marked
"hardware_validation_pending" unless executed on dedicated physical hardware.

Options:
  --output FILE   Write JSON result to FILE (default: stdout)
  --dry-run       Show planned read-only collection steps without writing output
  -h, --help      Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --output) OUT_FILE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [[ "${DRY_RUN}" == true ]]; then
  echo "[DRY-RUN] Would inspect /etc/os-release, uname, nproc, /proc/meminfo, and systemd-analyze (if available)."
  echo "[DRY-RUN] Would mark GPU/CUDA/NCCL/RDMA/power/thermal benchmarks as hardware_validation_pending."
  [[ -n "${OUT_FILE}" ]] && echo "[DRY-RUN] Would write JSON report to: ${OUT_FILE}"
  exit 0
fi

command -v jq >/dev/null 2>&1 || { echo "ERROR: jq is required." >&2; exit 1; }

TS="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
ARCH="$(uname -m)"
KERNEL="$(uname -r)"
CPUS="$(nproc)"
OS_PRETTY="unknown"
if [[ -r /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  OS_PRETTY="${PRETTY_NAME:-unknown}"
fi

MEM_TOTAL_KB="$(awk '/^MemTotal:/ {print $2; exit}' /proc/meminfo)"
MEM_AVAIL_KB="$(awk '/^MemAvailable:/ {print $2; exit}' /proc/meminfo)"

BOOT_STATUS="not_available"
BOOT_RAW="null"
if command -v systemd-analyze >/dev/null 2>&1; then
  boot_out="$(systemd-analyze time 2>/dev/null | head -n 1 || true)"
  if [[ -n "${boot_out}" ]]; then
    BOOT_STATUS="measured"
    BOOT_RAW="$(jq -Rn --arg v "${boot_out}" '$v')"
  fi
fi

RESULT="$(jq -n \
  --arg timestamp_utc "${TS}" \
  --arg os "${OS_PRETTY}" \
  --arg arch "${ARCH}" \
  --arg kernel "${KERNEL}" \
  --argjson cpu_count "${CPUS}" \
  --argjson mem_total_kb "${MEM_TOTAL_KB:-0}" \
  --argjson mem_avail_kb "${MEM_AVAIL_KB:-0}" \
  --arg boot_status "${BOOT_STATUS}" \
  --argjson boot_raw "${BOOT_RAW}" \
  '{
    schema_version: "1.0.0",
    baseline_version: "0.0.1",
    captured_utc: $timestamp_utc,
    host: {
      os: $os,
      architecture: $arch,
      kernel: $kernel,
      logical_cpus: $cpu_count
    },
    metrics: {
      boot_duration: { status: $boot_status, raw_output: $boot_raw },
      idle_memory: {
        status: "measured",
        mem_total_kb: $mem_total_kb,
        mem_available_kb: $mem_avail_kb,
        mem_used_estimate_kb: ($mem_total_kb - $mem_avail_kb)
      },
      idle_cpu_utilization: { status: "not_measured", value_percent: null },
      cpu_computational_throughput: { status: "not_measured", score: null },
      memory_bandwidth: { status: "not_measured", triad_gb_s: null },
      storage_throughput: { status: "not_measured", seq_read_mb_s: null, seq_write_mb_s: null },
      network_throughput: { status: "not_measured", gbps: null },
      gpu_utilization: { status: "hardware_validation_pending", value_percent: null },
      gpu_memory_utilization: { status: "hardware_validation_pending", note: "On DGX Spark UMA use /proc/meminfo helper" },
      cuda_computational_performance: { status: "hardware_validation_pending", tflops: null },
      nccl_communication_performance: { status: "hardware_validation_pending", busbw_gb_s: null },
      rdma_latency_and_bandwidth: { status: "hardware_validation_pending", latency_us: null, bandwidth_gbps: null },
      power_consumption: { status: "hardware_validation_pending", watts: null },
      thermal_behaviour: { status: "hardware_validation_pending", max_soc_c: null, max_gpu_c: null },
      system_stability: { status: "hardware_validation_pending", soak_hours: null, errors: null },
      recovery_behaviour: { status: "hardware_validation_pending", recovery_seconds: null },
      operating_system_overhead: { status: "not_measured", reference_comparison: null }
    }
  }')"

if [[ -n "${OUT_FILE}" ]]; then
  mkdir -p "$(dirname "${OUT_FILE}")"
  printf '%s\n' "${RESULT}" > "${OUT_FILE}"
  echo "Wrote baseline benchmark snapshot to ${OUT_FILE}"
else
  printf '%s\n' "${RESULT}"
fi
