#!/bin/sh
# Linker wrapper: resolve Fedora sysroot startup objects without hiding host /usr/lib64.
S=/home/rupesh/.local/opt/fedora-sysroot
set --
for arg in "$@"; do
  case "$arg" in
    Scrt1.o) set -- "$@" "$S/usr/lib64/Scrt1.o" ;;
    crti.o) set -- "$@" "$S/usr/lib64/crti.o" ;;
    crtn.o) set -- "$@" "$S/usr/lib64/crtn.o" ;;
    crt1.o) set -- "$@" "$S/usr/lib64/crt1.o" ;;
    *) set -- "$@" "$arg" ;;
  esac
done
exec /usr/bin/ld.bfd "$@"
