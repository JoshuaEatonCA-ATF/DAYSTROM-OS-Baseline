#!/usr/bin/env python3
"""
DAYSTROM OS — Baseline
Script: validate-repo.py
Purpose: Validate repository structure, JSON/YAML syntax, manifest schema compliance,
         license inventory integrity, and baseline provenance hygiene.
"""

from __future__ import annotations

import json
import os
import re
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    yaml = None

REPO_ROOT = Path(__file__).resolve().parent.parent

REQUIRED_PATHS = [
    "VERSION",
    "README.md",
    "ARCHITECTURE.md",
    "UPSTREAM.md",
    "HARDWARE.md",
    "DEVELOPMENT.md",
    "SECURITY.md",
    "CONTRIBUTING.md",
    "THIRD_PARTY_NOTICES.md",
    "CHANGELOG.md",
    "ROADMAP.md",
    "manifests/schema/manifest.schema.json",
    "manifests/arm64/ubuntu-24.04.5-arm64.json",
    "manifests/amd64/ubuntu-24.04.5-amd64.json",
    "manifests/dgx-spark/dgx-spark-gb10.json",
    "manifests/dgx-station/dgx-station-gb300.json",
    "sources/UPSTREAM_SOURCES.json",
    "licenses/COMPONENT_LICENSES.json",
    "licenses/LICENSING_POLICY.md",
    "docs/REPRODUCING_THE_BASELINE.md",
    "benchmarks/METHODOLOGY.md",
    "benchmarks/templates/baseline-benchmark-result.template.json",
    "reports/BASELINE-INITIALIZATION-REPORT.md",
]

REQUIRED_DIRS = [
    ".github/workflows",
    "upstream/ubuntu",
    "upstream/linux",
    "upstream/nvidia",
    "upstream/third-party",
    "manifests/arm64",
    "manifests/amd64",
    "manifests/dgx-spark",
    "manifests/dgx-station",
    "profiles/ubuntu-reference",
    "profiles/dgx-spark-reference",
    "profiles/dgx-station-reference",
    "profiles/virtual-arm64",
    "profiles/virtual-amd64",
    "packages/core",
    "packages/compute",
    "packages/networking",
    "packages/development",
    "packages/monitoring",
    "sources",
    "configurations",
    "provisioning",
    "scripts",
    "security",
    "benchmarks",
    "tests",
    "licenses",
    "docs",
    "reports",
]

VALID_VERIFICATION_STATUSES = {
    "documented",
    "inspected",
    "installed_verified",
    "hardware_validation_pending",
}

VALID_INSTALL_STATUSES = {
    "platform_default",
    "officially_supported_optional",
    "daystrom_future_candidate",
    "incompatible_or_unverified",
}

errors: list[str] = []


def check_structure() -> None:
    for rel in REQUIRED_DIRS:
        p = REPO_ROOT / rel
        if not p.is_dir():
            errors.append(f"Missing required directory: {rel}")
    for rel in REQUIRED_PATHS:
        p = REPO_ROOT / rel
        if not p.is_file() or p.stat().st_size == 0:
            errors.append(f"Missing or empty required file: {rel}")

    version_file = REPO_ROOT / "VERSION"
    if version_file.is_file():
        ver = version_file.read_text(encoding="utf-8").strip()
        if not re.match(r"^[0-9]+\.[0-9]+\.[0-9]+$", ver):
            errors.append(f"Invalid VERSION format: {ver!r}")


def check_json_files() -> None:
    for path in sorted(REPO_ROOT.rglob("*.json")):
        if ".git" in path.parts:
            continue
        try:
            with path.open("r", encoding="utf-8") as fh:
                json.load(fh)
        except Exception as exc:
            errors.append(f"Invalid JSON in {path.relative_to(REPO_ROOT)}: {exc}")


def check_yaml_files() -> None:
    if yaml is None:
        print("WARN: PyYAML not installed in active interpreter; skipping deep YAML parse.", file=sys.stderr)
        return
    for ext in ("*.yaml", "*.yml"):
        for path in sorted(REPO_ROOT.rglob(ext)):
            if ".git" in path.parts:
                continue
            try:
                with path.open("r", encoding="utf-8") as fh:
                    yaml.safe_load(fh)
            except Exception as exc:
                errors.append(f"Invalid YAML in {path.relative_to(REPO_ROOT)}: {exc}")


def check_manifests() -> None:
    manifest_files = [
        REPO_ROOT / "manifests/arm64/ubuntu-24.04.5-arm64.json",
        REPO_ROOT / "manifests/amd64/ubuntu-24.04.5-amd64.json",
        REPO_ROOT / "manifests/dgx-spark/dgx-spark-gb10.json",
        REPO_ROOT / "manifests/dgx-station/dgx-station-gb300.json",
    ]
    req_pkg_fields = {
        "package_name",
        "package_version",
        "architecture",
        "upstream_repository",
        "source_revision",
        "cryptographic_checksum",
        "license",
        "installation_status",
        "hardware_compatibility",
        "dependencies",
        "verification_status",
    }
    hex_re = re.compile(r"^[0-9a-f]{32,64}$")

    for mf in manifest_files:
        if not mf.is_file():
            continue
        data = json.loads(mf.read_text(encoding="utf-8"))
        rel = mf.relative_to(REPO_ROOT)
        for key in ("schema_version", "baseline_version", "manifest_id", "platform", "architecture", "retrieved_utc", "packages"):
            if key not in data:
                errors.append(f"{rel}: missing top-level field '{key}'")
        for idx, pkg in enumerate(data.get("packages", [])):
            missing = req_pkg_fields - set(pkg.keys())
            if missing:
                errors.append(f"{rel}: package[{idx}] missing fields {sorted(missing)}")
            vs = pkg.get("verification_status")
            if vs not in VALID_VERIFICATION_STATUSES:
                errors.append(f"{rel}: package[{idx}] invalid verification_status {vs!r}")
            inst = pkg.get("installation_status")
            if inst not in VALID_INSTALL_STATUSES:
                errors.append(f"{rel}: package[{idx}] invalid installation_status {inst!r}")
            cs = pkg.get("cryptographic_checksum")
            if cs is not None:
                val = cs.get("value", "")
                if not hex_re.match(val):
                    errors.append(f"{rel}: package[{idx}] invalid checksum hex {val!r}")


def check_licenses_and_sources() -> None:
    lic_path = REPO_ROOT / "licenses/COMPONENT_LICENSES.json"
    if lic_path.is_file():
        data = json.loads(lic_path.read_text(encoding="utf-8"))
        if not data.get("components"):
            errors.append("licenses/COMPONENT_LICENSES.json has no components")
        for idx, comp in enumerate(data.get("components", [])):
            for field in ("component", "spdx_expression", "category", "redistributable_in_repo"):
                if field not in comp:
                    errors.append(f"COMPONENT_LICENSES.json: component[{idx}] missing '{field}'")

    src_path = REPO_ROOT / "sources/UPSTREAM_SOURCES.json"
    if src_path.is_file():
        data = json.loads(src_path.read_text(encoding="utf-8"))
        if not data.get("components"):
            errors.append("sources/UPSTREAM_SOURCES.json has no components")


def main() -> int:
    check_structure()
    check_json_files()
    check_yaml_files()
    check_manifests()
    check_licenses_and_sources()

    if errors:
        print(f"VALIDATION FAILED ({len(errors)} error(s)):", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print("PASS: Repository structure, JSON/YAML, manifests, sources, and licenses validated.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
