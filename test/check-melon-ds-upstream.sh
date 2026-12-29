#!/usr/bin/env bash
# Test: MelonDS core upstream references must point to rafaelvcaetano/melonDS-android
# This test fails if any file still references the old upstream JesseTG/melonds-ds,
# which is the bug reported in issue Squirbie/handheld-link-cores#2.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

echo "==> Checking that no file still references the old MelonDS upstream JesseTG/melonds-ds"

if grep -rn "JesseTG/melonds-ds" "$REPO_ROOT" --exclude-dir=.git --exclude-dir=test 2>/dev/null; then
    echo "FAIL: found references to old upstream JesseTG/melonds-ds"
    FAIL=1
else
    echo "OK: no references to old upstream JesseTG/melonds-ds"
fi

echo "==> Checking that expected files reference the new upstream rafaelvcaetano/melonDS-android"

for f in \
    README.md \
    README.ko.md \
    UPSTREAM.md \
    UPSTREAM.ko.md \
    cores/MANIFEST.ds.jsonl \
    cores/ds-melonds-ds/README.md \
    cores/ds-melonds-ds/README.ko.md; do
    path="$REPO_ROOT/$f"
    if ! grep -q "rafaelvcaetano/melonDS-android" "$path" 2>/dev/null; then
        echo "FAIL: $f does not reference new upstream rafaelvcaetano/melonDS-android"
        FAIL=1
    else
        echo "OK: $f references new upstream"
    fi
done

if [ "$FAIL" -ne 0 ]; then
    echo "RESULT: FAIL"
    exit 1
fi
echo "RESULT: PASS"
