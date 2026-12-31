#!/bin/sh
# Clang wrapper for running Blood inside a user namespace with package-allowed system roots.
LLVM_DIR=/home/rupesh/.local/opt/LLVM-23.1.8-Linux-X64
CLANG="$LLVM_DIR/bin/clang-23"
FEDORA_SYSROOT=/home/rupesh/.local/opt/fedora-sysroot
exec "$CLANG" \
  --sysroot=/ \
  -resource-dir=/usr/local/lib/clang/23 \
  -isystem /usr/include \
  -isystem /usr/local/lib/gcc/include \
  -B"$FEDORA_SYSROOT/usr/lib/gcc/x86_64-redhat-linux/16" \
  -L"$FEDORA_SYSROOT/usr/lib64" \
  -L"$FEDORA_SYSROOT/usr/lib/gcc/x86_64-redhat-linux/16" \
  "$@"
