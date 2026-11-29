#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
root=$(pwd -P)
out=${OUT_DIR:-$root/../moon-docker-out}
export PATH="${CLANG_DIR:-$root/../clang-r383902b}/bin:$PATH"
export COMPILE_PLATFORM=oppo6769 OPPO_COMPILE_PLATFORM=oppo6769

args=(O="$out" ARCH=arm64 CC=clang LD=ld.lld NM=llvm-nm OBJCOPY=llvm-objcopy
      HOSTCFLAGS=-fcommon CROSS_COMPILE=aarch64-linux-gnu- CLANG_TRIPLE=aarch64-linux-gnu-)
make "${args[@]}" moon_defconfig
make -j"${JOBS:-4}" "${args[@]}" "$@"
