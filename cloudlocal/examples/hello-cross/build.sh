#!/usr/bin/env bash
# Builds and tests the project for one target.
# Usage: ./build.sh [native|aarch64|armhf]
set -Eeuo pipefail

cd "$(dirname "$0")"
target="${1:-native}"
# Directory holding the toolchain files installed by Ansible.
toolchains="${TOOLCHAIN_DIR:-/usr/local/share/cloudlocal}"

case "$target" in
  native) options=() ;;
  aarch64 | armhf) options=(--toolchain "$toolchains/$target.cmake") ;;
  *) echo "usage: $0 [native|aarch64|armhf]" >&2; exit 2 ;;
esac

cmake -S . -B "build/$target" -G Ninja "${options[@]}"
cmake --build "build/$target"
ctest --test-dir "build/$target" --output-on-failure
