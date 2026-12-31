#!/usr/bin/env bash
# failing-test: validate the PS1/Dreamcast/N64 link-core wiring before any build.
# Runs as part of the handheld-link-cores acceptance checks.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAIL=0

say() { printf '[%s] %s\n' "$1" "$2"; }

# --- helpers --------------------------------------------------------------

have_manifest_entry() {
  local pkg="$1" file="$2"
  grep -q "\"folder\": \"$pkg\"" "$file"
}

have_all_pkgs() {
  grep -q "\b$1\b" "$ROOT/install.sh"
}

have_pkg_meta_case() {
  grep -q "    $1)" "$ROOT/install.sh"
}

have_readme_row() {
  local pkg="$1" file="$2"
  grep -Fq "cores/${pkg}/" "$file"
}

have_readme_ko_row() {
  local pkg="$1" file="$2"
  grep -Fq "cores/${pkg}/README.ko.md)" "$file"
}

# --- manifest entries -----------------------------------------------------

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if have_manifest_entry "$pkg" "$ROOT/cores/MANIFEST.misc.jsonl"; then
    say PASS "manifest entry for $pkg"
  else
    say FAIL "manifest entry missing for $pkg"
    FAIL=1
  fi
done

# --- install.sh ALL_PKGS --------------------------------------------------

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if have_all_pkgs "$pkg"; then
    say PASS "ALL_PKGS contains $pkg"
  else
    say FAIL "ALL_PKGS missing $pkg"
    FAIL=1
  fi
done

# --- install.sh pkg_meta cases --------------------------------------------

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if have_pkg_meta_case "$pkg"; then
    say PASS "pkg_meta case for $pkg"
  else
    say FAIL "pkg_meta case missing for $pkg"
    FAIL=1
  fi
done

# --- README table rows ----------------------------------------------------

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if have_readme_row "$pkg" "$ROOT/README.md"; then
    say PASS "README.md row for $pkg"
  else
    say FAIL "README.md row missing for $pkg"
    FAIL=1
  fi
done

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if have_readme_ko_row "$pkg" "$ROOT/README.ko.md"; then
    say PASS "README.ko.md row for $pkg"
  else
    say FAIL "README.ko.md row missing for $pkg"
    FAIL=1
  fi
done

# --- STANDARDIZATION.md ---------------------------------------------------

if [ -f "$ROOT/docs/STANDARDIZATION.md" ]; then
  say PASS "docs/STANDARDIZATION.md exists"
else
  say FAIL "docs/STANDARDIZATION.md missing"
  FAIL=1
fi

# --- core folders ---------------------------------------------------------

for pkg in ps1-pcsx-rearmed-link dreamcast-flycast-link n64-mupen64plus-link; do
  if [ -d "$ROOT/cores/$pkg" ] && [ -f "$ROOT/cores/$pkg/patches/series" ]; then
    say PASS "core folder $pkg with patches/series"
  else
    say FAIL "core folder $pkg incomplete"
    FAIL=1
  fi
done

if [ "$FAIL" -ne 0 ]; then
  say RESULT "FAIL: link-core wiring incomplete"
  exit 1
fi
say RESULT "PASS: link-core wiring complete"
