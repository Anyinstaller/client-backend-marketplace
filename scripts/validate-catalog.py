#!/usr/bin/env python3
from __future__ import annotations

import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "catalog.toml"
REPOSITORY = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$")
RELEASE_PART = re.compile(r"^[A-Za-z0-9_.-]+$")
SHA256 = re.compile(r"^[0-9a-fA-F]{64}$")


def fail(message: str) -> None:
    print(message, file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    with CATALOG.open("rb") as handle:
        catalog = tomllib.load(handle)

    if catalog.get("schema") != 1:
        fail("catalog schema must be 1")
    components = catalog.get("components")
    if not isinstance(components, list) or not components:
        fail("catalog must contain at least one component")

    seen: set[str] = set()
    required = {
        "id",
        "name",
        "kind",
        "repository",
        "asset",
        "checksum_asset",
        "release_tag",
        "sha256",
        "license",
        "executable",
    }
    for index, component in enumerate(components):
        if not isinstance(component, dict):
            fail(f"component {index} must be a table")
        missing = required - component.keys()
        if missing:
            fail(f"component {index} is missing: {', '.join(sorted(missing))}")
        component_id = component["id"]
        if not isinstance(component_id, str) or not component_id:
            fail(f"component {index} has an invalid id")
        key = component_id.lower()
        if key in seen:
            fail(f"duplicate component id: {component_id}")
        seen.add(key)
        if component["kind"] not in {"client", "backend", "stub"}:
            fail(f"component {component_id} has an invalid kind")
        if not REPOSITORY.fullmatch(str(component["repository"])):
            fail(f"component {component_id} has an invalid repository")
        for field in ("asset", "checksum_asset", "release_tag"):
            if not RELEASE_PART.fullmatch(str(component[field])):
                fail(f"component {component_id} has an invalid {field}")
        if not SHA256.fullmatch(str(component["sha256"])):
            fail(f"component {component_id} has an invalid sha256")
        if not str(component["license"]).strip():
            fail(f"component {component_id} is missing a license")

    packager_path = ROOT / "packager.toml"
    with packager_path.open("rb") as handle:
        packager = tomllib.load(handle)
    if packager.get("schema") != 1:
        fail("packager.toml schema must be 1")
    if not RELEASE_PART.fullmatch(str(packager.get("tag", ""))):
        fail("packager.toml has an invalid tag")
    if not RELEASE_PART.fullmatch(str(packager.get("asset", ""))):
        fail("packager.toml has an invalid asset")
    if not SHA256.fullmatch(str(packager.get("sha256", ""))):
        fail("packager.toml has an invalid sha256")

    print(f"catalog OK: {len(components)} component(s), packager manifest OK")


if __name__ == "__main__":
    main()
