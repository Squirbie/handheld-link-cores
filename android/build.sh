#!/usr/bin/env bash
# Builds one of our cores for Android (arm64-v8a).
#
#   NDK=/path/to/android-ndk ./build.sh <core> <source folder> [output folder]
#
# <source folder> is the upstream tree with our patches applied, for example source-gb-gambatte-link/gambatte-libretro
# out of source-gb-gambatte-link.tar.xz on the release page. The result is <output folder>/<core>_libretro_android.so.
#
# Cores: gambatte mgba_dual gpsp mednafen_wswan_dual mednafen_ngp_dual genesisplusgx_gg_dual genesis_plus_gx picodrive
#        pcsx_rearmed melondsds bluemsx fceumm dosbox_pure mame2003_plus mame2010 fbneo
#
# The published files were built with NDK 28.2.13676358 on macOS. With the same NDK there you get the same files, byte
# for byte. Also needed: bash and make; cmake for mgba_dual and melondsds, ninja for melondsds, perl and xz for fbneo.
# J=4 sets the number of parallel jobs.
set -eo pipefail

die() { echo "$*" >&2; exit 1; }
[ $# -ge 2 ] || { sed -n '3,15s/^# \{0,1\}//p' "$0"; exit 1; }
CORE=$1
SRC=$(cd "$2" && pwd)
mkdir -p "${3:-out}"
OUT=$(cd "${3:-out}" && pwd)
J=${J:-2}
case "$SRC$OUT" in *' '*) die "The build files of some cores can't handle a space in the path: $SRC";; esac
[ -x "$NDK/ndk-build" ] || die "Set NDK to the folder of the Android NDK (28.2.13676358 was used)."
BIN=$(echo "$NDK"/toolchains/llvm/prebuilt/*/bin)

# Oldest Android version the file runs on: 21 = 5.0, 24 = 7.0, 28 = 9 (blueMSX needs a function that came with 9)
case $CORE in
  gpsp|pcsx_rearmed|mame2003_plus|mame2010|fbneo) API=21;;
  bluemsx) API=28;;
  *) API=24;;
esac
PAGE=-Wl,-z,max-page-size=16384        # Android 15 and newer can run with 16 KB memory pages

# The same file comes out in any folder and at any time: no folder names and no build date in it
MAP="-ffile-prefix-map=$SRC=. -ffile-prefix-map=$(dirname "$SRC")/deps=deps"
export SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-1798502400}

# For the Makefiles that call gcc, g++, ld and so on by name
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
# How often real games go through each function and branch (only fbneo has such a file). It makes the core faster
PROFILE=${PROFILE:-$(dirname "$SRC")/patches/profile/$CORE.profdata.xz}
if [ -f "$PROFILE" ]; then
  xz -dc "$PROFILE" > "$T/core.profdata"
  MAP="$MAP -fprofile-instr-use=$T/core.profdata -Wno-profile-instr-unprofiled -Wno-profile-instr-out-of-date"
fi
tool() { printf '#!/bin/bash\nexec %s "$@"\n' "$2" > "$T/$1"; chmod +x "$T/$1"; }
for x in gcc cc; do tool $x "$BIN/aarch64-linux-android$API-clang $PAGE $MAP"; done
for x in g++ c++; do tool $x "$BIN/aarch64-linux-android$API-clang++ $PAGE $MAP -static-libstdc++"; done
for x in nm objcopy strip ar ranlib; do tool $x "$BIN/llvm-$x"; done
# ld.lld doesn't know this option of GNU ld
printf '#!/bin/bash\na=(); for x in "$@"; do [ "$x" = --force-group-allocation ] || a+=("$x"); done\nexec %s "${a[@]}"\n' "$BIN/ld.lld" > "$T/ld"
chmod +x "$T/ld"
command -v md5sum > /dev/null || tool md5sum "md5 -r"
HOST=$PATH
export PATH="$T:$PATH"

cd "$SRC"
done_() { strip --strip-unneeded -o "$OUT/${CORE}_libretro_android.so" "$1"; }
ndk() {   # ndk <more values>, in the folder that has jni/
  "$NDK/ndk-build" -C jni -j"$J" NDK_TOOLCHAIN_VERSION=clang APP_ABI=arm64-v8a APP_PLATFORM=android-$API \
    APP_STL=c++_static APP_OPTIM=release APP_CFLAGS="$MAP" APP_LDFLAGS="$PAGE" "$@"
  cp libs/arm64-v8a/libretro.so "$OUT/${CORE}_libretro_android.so"
}
cmake_() { cmake -DCMAKE_TOOLCHAIN_FILE="$NDK/build/cmake/android.toolchain.cmake" -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-$API -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_C_FLAGS="$MAP" -DCMAKE_CXX_FLAGS="$MAP" -DCMAKE_ASM_FLAGS="$MAP" "$@"; }

case $CORE in
gambatte)
  make -j"$J" platform=unix CC=gcc CXX=g++ 'GIT_VERSION="-4041d5a-hb-v5irh5"' STATIC_LINKING=0
  done_ gambatte_libretro.so;;
mgba_dual)
  cmake_ -S . -B build -DLIBMGBA_ONLY=ON -DBUILD_LIBRETRO=ON -DLIBRETRO_DUAL=ON -DM_CORE_GB=OFF \
    -DCMAKE_SHARED_LINKER_FLAGS="$PAGE" -DCMAKE_MODULE_LINKER_FLAGS="$PAGE"
  cmake --build build --target mgba_libretro -- -j"$J"
  done_ "$(find build -name 'mgba_dual_libretro*.so' | head -1)";;
gpsp)
  ndk GIT_VERSION='"6d362f6-hb7"';;
mednafen_wswan_dual)
  B=$SRC/b; rm -rf "$B"; mkdir "$B"
  printf '#define GIT_VERSION " f01a6988+ownsave+rot+pr"\n' > "$B/ver.h"
  echo "-O2 -DNDEBUG -fPIC -I. -Imednafen -Imednafen/include -Ilibretro-common/include -DSIZEOF_DOUBLE=8 -DMEDNAFEN_VERSION_NUMERIC=931 -DMPC_FIXED_POINT -DSTDC_HEADERS -D__STDC_LIMIT_MACROS -D__LIBRETRO__ -D_LOW_ACCURACY_ -DINLINE=inline -DWANT_16BPP -DWANT_STEREO_SOUND -DFRONTEND_SUPPORTS_RGB565 -include $B/ver.h -w" > "$B/flags"
  S="mednafen/wswan/sound.c mednafen/wswan/interrupt.c mednafen/wswan/comm.c mednafen/wswan/rtc.c mednafen/wswan/tcache.c mednafen/wswan/gfx.c mednafen/wswan/wswan-memory.c mednafen/wswan/v30mz.c mednafen/wswan/eeprom.c mednafen/sound/Blip_Buffer.c mednafen/mempatcher.c mednafen/state.c mednafen/settings.c libretro.c libretro-common/compat/compat_strl.c libretro-common/compat/compat_snprintf.c"
  for s in $S; do gcc @"$B/flags" -c -o "$B/inner_$(echo "$s" | tr / _).o" "$s"; done
  CC=gcc NM=nm bash dual/build_dual.sh linux "$B" "$S"
  done_ "$B/mednafen_wswan_dual_libretro.so";;
mednafen_ngp_dual)
  make -j"$J" -f dual/Makefile.dual CC=gcc CXX=g++ ARCH_FLAGS= GIT_VERSION=os5rtc build_dual/mednafen_ngp_dual_libretro.so
  done_ build_dual/mednafen_ngp_dual_libretro.so;;
genesisplusgx_gg_dual)
  ARCH_FLAGS=" " bash dual/build_dual.sh "-302fe82"
  done_ build_dual/genesisplusgx_gg_dual_libretro.so;;
genesis_plus_gx)
  make -j"$J" -f Makefile.libretro platform=unix CC=gcc CXX=g++ GIT_VERSION="-302fe82-hb3"
  done_ genesis_plus_gx_libretro.so;;
picodrive)          # upstream leaves the SH2 recompiler out on arm64; without it 32X games are slow and differ from Linux
  ndk GIT_REVISION=-ea492cc use_sh2drc=1;;
pcsx_rearmed)
  ndk;;
melondsds)          # without patch 0001, which needs the memory allocator of glibc, and without the OpenGL renderer
  if grep -q posix_memalign src/libretro/config/console.cpp; then
    patch -R -p1 --binary < "${PATCHES:-$SRC/../patches}/0001-rom-file-mapping.patch"
  fi
  D=()              # the libraries that CMake would download, if they are in ../deps
  if [ -d "$SRC/../deps" ]; then
    for x in "$SRC"/../deps/*/; do
      n=$(basename "$x"); D+=("-DFETCHCONTENT_SOURCE_DIR_$(echo "$n" | tr a-z A-Z)=$(cd "$x" && pwd)")
    done
    x=$(cd "$SRC/../deps" && pwd); D+=("-DCMAKE_MODULE_PATH=$x/melonDS/cmake;$x/embed-binaries/cmake")
  fi
  cmake_ -S . -B build -G Ninja -DANDROID_STL=c++_static -DENABLE_JIT=ON -DENABLE_LTO_RELEASE=OFF -DENABLE_NETWORKING=ON \
    -DENABLE_OGLRENDERER=OFF -DENABLE_THREADED_RENDERER=ON -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,nodelete $PAGE" \
    -DCMAKE_MODULE_LINKER_FLAGS="-Wl,-z,nodelete $PAGE" "${D[@]}"
  cmake --build build --target melondsds_libretro -j"$J"
  done_ "$(find build/src/libretro -name 'melondsds_libretro*.so' | head -1)";;
bluemsx)
  make -j"$J" -f Makefile.libretro platform=unix CXX=g++ GIT_VERSION=" 572c918" \
    CC="gcc -Wno-incompatible-function-pointer-types -Wno-int-conversion -Wno-implicit-function-declaration"
  done_ bluemsx_libretro.so;;
fceumm)
  make -j"$J" -f Makefile.libretro platform=unix CC=gcc GIT_VERSION="-63643ba-hb11"
  done_ fceumm_libretro.so;;
dosbox_pure)
  cd jni
  "$NDK/ndk-build" -j"$J" NDK_PROJECT_PATH="$SRC" NDK_APPLICATION_MK="$PWD/Application.mk" APP_BUILD_SCRIPT="$PWD/Android.mk" \
    APP_ABI=arm64-v8a APP_PLATFORM=android-$API APP_STL=c++_static APP_CFLAGS="$MAP" APP_LDFLAGS="$PAGE"
  done_ "$(ls "$SRC"/libs/arm64-v8a/*.so | head -1)";;
mame2003_plus)
  ndk GIT_VERSION='" dff0ba63"';;
mame2010)
  ndk GIT_VERSION='" 16a9093"';;
fbneo)
  cd src/burner/libretro
  PATH=$HOST make -s platform=unix generate-files       # small programs that run on this computer
  ndk GIT_VERSION=a559778-hlc1 GIT_DATE=261225;;
*) die "Unknown core: $CORE";;
esac
ls -l "$OUT/${CORE}_libretro_android.so"
