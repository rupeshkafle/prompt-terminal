#!/bin/sh
# LLD wrapper for Blood linking against the user-local Fedora sysroot.
FEDORA_SYSROOT=/home/rupesh/.local/opt/fedora-sysroot
exec /home/rupesh/.local/opt/LLVM-23.1.8-Linux-X64/bin/ld.lld \
  -L/usr/lib64 \
  -L/usr/local/lib64 \
  -L"$FEDORA_SYSROOT/usr/lib64" \
  -L"$FEDORA_SYSROOT/usr/lib/gcc/x86_64-redhat-linux/16" \
  "$@"
