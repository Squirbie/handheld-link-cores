#!/usr/bin/env bash
# Test: PS1, Dreamcast and N64 cores are wired into the library (issue #1 — Library standardization).
#
# This test FAILS without the change because the new packages are not referenced anywhere:
#   - no manifest entry in cores/MANIFEST.misc.jsonl
#   - no row in README.md "What's inside" table
#   - no entry in install.sh ALL_PKGS / pkg_meta()
#
# With the change it passes: every new package has a manifest entry, a README row,
# and an install.sh case. It does not require a built core (these are planned placeholders
# with no prebuilt file yet), so it only checks documentation/manifest wiring.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

MANIFEST="$REPO_ROOT/cores/MANIFEST.misc.jsonl"
README="$REPO_ROOT/README.md"
INSTALL="$REPO_ROOT/install.sh"

# --- packages we expect to be wired up ---
NEW_PKGS="ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link"

echo "==> Checking manifest entries for the new cores"
for pkg in $NEW_PKGS; do
    if grep -q "\"folder\": \"$pkg\"" "$MANIFEST" 2>/dev/null; then
        echo "OK: manifest has $pkg"
    else
        echo "FAIL: manifest missing $pkg"
        FAIL=1
    fi
done

echo "==> Checking README 'What's inside' rows for the new cores"
for pkg in $NEW_PKGS; do
    if grep -q "\`$pkg\`" "$README" 2>/dev/null; then
        echo "OK: README row has $pkg"
    else
        echo "FAIL: README missing row for $pkg"
        FAIL=1
    fi
done

echo "==> Checking install.sh wiring (ALL_PKGS + pkg_meta case) for the new cores"
for pkg in $NEW_PKGS; do
    if grep -q "$pkg" "$INSTALL" 2>/dev/null; then
        echo "OK: install.sh references $pkg"
    else
        echo "FAIL: install.sh missing $pkg"
        FAIL=1
    fi
done

echo "==> Checking each new core folder exists with README.md and patches/"
for pkg in $NEW_PKGS; do
    dir="$REPO_ROOT/cores/$pkg"
    if [ -d "$dir" ] && [ -f "$dir/README.md" ] && [ -d "$dir/patches" ]; then
        echo "OK: $dir exists with README.md and patches/"
    else
        echo "FAIL: $dir missing README.md or patches/"
        FAIL=1
    fi
done

echo "==> Checking the standardization doc exists"
if [ -f "$REPO_ROOT/docs/STANDARDIZATION.md" ]; then
    echo "OK: docs/STANDARDIZATION.md exists"
else
    echo "FAIL: docs/STANDARDIZATION.md missing"
    FAIL=1
fi

if [ "$FAIL" -ne 0 ]; then
    echo "RESULT: FAIL"
    exit 1
fi
echo "RESULT: PASS"
