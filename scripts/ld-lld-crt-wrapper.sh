#!/usr/bin/env bash
# LLD wrapper: resolve Fedora sysroot startup objects for direct Blood/LLD linking.
S=/home/rupesh/.local/opt/fedora-sysroot
REAL=/home/rupesh/.hermes/cache/scratch/prompt-llvm-bin/ld.lld.real
args=()
for arg in "$@"; do
  case "$arg" in
    Scrt1.o) args+=("$S/usr/lib64/Scrt1.o") ;;
    crti.o) args+=("$S/usr/lib64/crti.o") ;;
    crtn.o) args+=("$S/usr/lib64/crtn.o") ;;
    crt1.o) args+=("$S/usr/lib64/crt1.o") ;;
    *) args+=("$arg") ;;
  esac
done
exec -a ld.lld "$REAL" "${args[@]}"
