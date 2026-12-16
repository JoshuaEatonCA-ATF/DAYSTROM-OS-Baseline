#!/usr/bin/env bash
# DAYSTROM OS — Baseline
# Script: check-dependencies.sh
# Purpose: Inspect a profile's APT package list against local apt-cache to detect
#          installed, available, or missing packages without installing anything.
# Safety: Read-only; never runs apt-get install or modifies system state.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PROFILE="ubuntu-reference"

usage() {
  cat <<'EOF'
Usage: check-dependencies.sh [--profile PROFILE_NAME] [--help]

Checks APT package availability and installation status for a Baseline profile.
Read-only: does NOT install or modify packages.

Profiles:
  ubuntu-reference (default)
  virtual-arm64
  virtual-amd64
  dgx-spark-reference
  dgx-station-reference

Options:
  --profile NAME   Profile directory name under profiles/
  -h, --help       Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PROFILE="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

PROFILE_FILE="${REPO_ROOT}/profiles/${PROFILE}/profile.yaml"
if [[ ! -f "${PROFILE_FILE}" ]]; then
  echo "ERROR: Profile not found: ${PROFILE_FILE}" >&2
  exit 1
fi

command -v apt-cache >/dev/null 2>&1 || { echo "ERROR: apt-cache not available on this host." >&2; exit 1; }

# Extract package names from profile.yaml via Python (system python3 or pyenv python3)
PY_BIN="python3"
if [[ -x /usr/bin/python3 ]] && /usr/bin/python3 -c "import yaml" >/dev/null 2>&1; then
  PY_BIN="/usr/bin/python3"
fi

mapfile -t PACKAGES < <("${PY_BIN}" - "${PROFILE_FILE}" <<'PYEOF'
import sys
path = sys.argv[1]
try:
    import yaml
    with open(path, "r", encoding="utf-8") as fh:
        data = yaml.safe_load(fh)
    pkgs = []
    if isinstance(data.get("apt_packages"), dict):
        for v in data["apt_packages"].values():
            if isinstance(v, list):
                pkgs.extend(v)
    if isinstance(data.get("platform_default_packages"), list):
        pkgs.extend(data["platform_default_packages"])
    for p in pkgs:
        if isinstance(p, str) and " " not in p:
            print(p)
except ImportError:
    # Minimal fallback parser for simple YAML list items
    in_section = False
    with open(path, "r", encoding="utf-8") as fh:
        for line in fh:
            stripped = line.strip()
            if stripped.startswith(("apt_packages:", "platform_default_packages:")):
                in_section = True
                continue
            if in_section and line and not line.startswith(" ") and not line.startswith("-"):
                in_section = False
            if in_section and stripped.startswith("- "):
                val = stripped[2:].strip().strip('"').strip("'")
                if " " not in val:
                    print(val)
PYEOF
)

if [[ ${#PACKAGES[@]} -eq 0 ]]; then
  echo "No packages listed for profile '${PROFILE}'."
  exit 0
fi

echo "=== Dependency Check for Profile: ${PROFILE} ==="
printf "%-36s %-20s %-30s\n" "PACKAGE" "STATUS" "CANDIDATE"
printf "%-36s %-20s %-30s\n" "------------------------------------" "--------------------" "------------------------------"

MISSING_COUNT=0
for pkg in "${PACKAGES[@]}"; do
  policy_out="$(apt-cache policy "${pkg}" 2>/dev/null || true)"
  installed="$(awk '/Installed:/ {print $2; exit}' <<< "${policy_out}")"
  candidate="$(awk '/Candidate:/ {print $2; exit}' <<< "${policy_out}")"
  if [[ -z "${candidate}" || "${candidate}" == "(none)" ]]; then
    status="UNAVAILABLE"
    candidate="(none)"
    MISSING_COUNT=$((MISSING_COUNT + 1))
  elif [[ -n "${installed}" && "${installed}" != "(none)" ]]; then
    status="INSTALLED"
  else
    status="AVAILABLE"
  fi
  printf "%-36s %-20s %-30s\n" "${pkg}" "${status}" "${candidate}"
done

echo ""
echo "Total checked: ${#PACKAGES[@]} | Unavailable in current APT repos: ${MISSING_COUNT}"
if [[ "${PROFILE}" == dgx-* && ${MISSING_COUNT} -gt 0 ]]; then
  echo "Note: NVIDIA DGX/CUDA packages require official NVIDIA APT repositories configured on supported hardware."
fi
