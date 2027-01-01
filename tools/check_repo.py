#!/usr/bin/env python3
"""Source hygiene checks for the public ZLflash repository.

This is intentionally dependency-free so it can run in GitHub Actions.
It does not attempt to prove legal compliance; it only blocks common
accidental leaks of keys, APKs, official client binaries, and test hooks.
"""

from __future__ import annotations

import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

SKIP_DIRS = {".git", "build", "dist", "out"}
SKIP_REL_PREFIXES = ("vendor/stage/", "vendor/official/")
FORBIDDEN_SUFFIXES = {
    ".keystore", ".jks", ".p12", ".pfx", ".pem", ".key",
    ".apk", ".aab", ".dll", ".exe", ".msi",
}
FORBIDDEN_NAMES = {
    "aseer-local.keystore", "aseer.log",
    "login.swf", "userinfoui.swf", "client.swf", "aseer.swf",
    "dll.xml", "seer.xml", "server.xml",
}
CODE_ROOTS = ("app/src/", "client-loader/", "stubs/", "ane/")
CODE_SUFFIXES = {".as", ".java"}
TEST_MARKERS = (
    "aseerTest", "stallHitFix", "stallServerName", "test hook",
    "test forced", "dumpPanelTree", "PacketProbe", "PKT_PROBE",
)
SECRET_MARKERS = (
    "-----BEGIN PRIVATE KEY-----",
    "-----BEGIN RSA PRIVATE KEY-----",
    "github_pat_",
    "ghp_",
)
TEXT_SUFFIXES = {
    ".as", ".java", ".md", ".txt", ".xml", ".yml", ".yaml", ".json",
    ".ps1", ".py", ".properties", ".gitignore", ".gitattributes", ".editorconfig",
}


def relative(path: pathlib.Path) -> str:
    return path.relative_to(ROOT).as_posix()


def iter_files():
    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        rel = relative(path)
        parts = path.relative_to(ROOT).parts
        if any(part in SKIP_DIRS for part in parts):
            continue
        if any(rel.startswith(prefix) for prefix in SKIP_REL_PREFIXES):
            continue
        yield path, rel


def main() -> int:
    errors: list[str] = []
    scanned = 0

    for path, rel in iter_files():
        scanned += 1
        suffix = path.suffix.lower()
        name = path.name.lower()

        if suffix in FORBIDDEN_SUFFIXES:
            errors.append(f"forbidden file type: {rel}")
        if name in FORBIDDEN_NAMES:
            errors.append(f"official or private file should not be tracked: {rel}")
        if path.stat().st_size > 95 * 1024 * 1024:
            errors.append(f"file exceeds GitHub's 100 MB limit: {rel}")

        rel_lower = rel.lower()
        if any(rel_lower.startswith(prefix) for prefix in CODE_ROOTS) and suffix in CODE_SUFFIXES:
            text = path.read_text(encoding="utf-8", errors="replace")
            for marker in TEST_MARKERS:
                if marker in text:
                    errors.append(f"test hook marker {marker!r} in {rel}")

        if suffix in TEXT_SUFFIXES and rel != "tools/check_repo.py":
            text = path.read_text(encoding="utf-8", errors="replace")
            for marker in SECRET_MARKERS:
                if marker in text:
                    errors.append(f"secret-like marker found in {rel}")

    if errors:
        print("Repository hygiene check failed:")
        for error in errors:
            print(" -", error)
        return 1

    print(f"Repository hygiene check passed ({scanned} files scanned).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
