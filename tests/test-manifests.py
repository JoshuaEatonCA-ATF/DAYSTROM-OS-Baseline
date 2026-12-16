#!/usr/bin/env python3
"""
DAYSTROM OS — Baseline
Test: test-manifests.py
Purpose: Deep validation of platform manifests, benchmark templates, and upstream provenance rules.
         Verifies no fabricated placeholder hashes or unmeasured benchmark values exist.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

PLACEHOLDER_PATTERNS = [
    re.compile(r"^0{32,}$"),
    re.compile(r"^f{32,}$", re.IGNORECASE),
    re.compile(r"deadbeef", re.IGNORECASE),
    re.compile(r"1234567890abcdef", re.IGNORECASE),
    re.compile(r"placeholder|todo|tbd|fake", re.IGNORECASE),
]

errors: list[str] = []


def check_no_placeholder_checksum(context: str, value: str | None) -> None:
    if value is None:
        return
    for pat in PLACEHOLDER_PATTERNS:
        if pat.search(value):
            errors.append(f"{context}: suspicious/placeholder checksum detected: {value!r}")


def validate_manifests() -> None:
    manifests = sorted((REPO_ROOT / "manifests").glob("*/*.json"))
    manifests = [m for m in manifests if m.parent.name != "schema"]
    if len(manifests) < 4:
        errors.append(f"Expected at least 4 platform manifests, found {len(manifests)}")

    for mf in manifests:
        data = json.loads(mf.read_text(encoding="utf-8"))
        rel = str(mf.relative_to(REPO_ROOT))
        for art in data.get("artifacts", []):
            check_no_placeholder_checksum(f"{rel} artifact {art.get('name')}", art.get("checksum_value"))
        for pkg in data.get("packages", []):
            cs = pkg.get("cryptographic_checksum")
            if isinstance(cs, dict):
                check_no_placeholder_checksum(f"{rel} package {pkg.get('package_name')}", cs.get("value"))

        # Guard critical DGX Spark domain invariants
        if data.get("manifest_id") == "dgx-spark-gb10":
            by_name = {p["package_name"]: p for p in data.get("packages", [])}
            if by_name.get("nvidia-fabricmanager", {}).get("installation_status") != "incompatible_or_unverified":
                errors.append(f"{rel}: nvidia-fabricmanager must be marked incompatible_or_unverified on DGX Spark")
            if by_name.get("doca-bos8-latest-repo", {}).get("installation_status") != "incompatible_or_unverified":
                errors.append(f"{rel}: doca-bos8-latest-repo must be marked incompatible_or_unverified on DGX Spark")


def validate_benchmark_template() -> None:
    tpl_path = REPO_ROOT / "benchmarks/templates/baseline-benchmark-result.template.json"
    tpl = json.loads(tpl_path.read_text(encoding="utf-8"))
    if tpl.get("captured_utc") is not None:
        errors.append("Benchmark template must have captured_utc = null (no fabricated measurements)")
    metrics = tpl.get("metrics", {})
    if len(metrics) < 17:
        errors.append(f"Benchmark template must define all 17 categories, found {len(metrics)}")
    for k, v in metrics.items():
        if v.get("status") not in ("not_measured", "hardware_validation_pending"):
            errors.append(f"Benchmark template metric '{k}' must not be marked measured: {v.get('status')!r}")


def main() -> int:
    print("=== [TEST] Manifest Provenance & Benchmark Template Integrity ===")
    validate_manifests()
    validate_benchmark_template()

    if errors:
        print(f"FAIL ({len(errors)} error(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print("PASS: All platform manifests and benchmark templates passed provenance checks.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
