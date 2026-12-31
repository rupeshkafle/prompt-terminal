#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
version=""
binary="$repo_root/target/prompt"
wgpu_lib=""
out="$repo_root/dist"
formats="all"

usage() {
  cat <<'EOF'
Usage: scripts/package-linux.sh [options]

  --version <x.y.z>       Package version. Defaults to VERSION_TRIPLE from args.blood.
  --binary <path>         Built prompt binary. Default target/prompt.
  --wgpu-lib <path>       libwgpu_native.so to bundle. Auto-detected if possible.
  --out <dir>             Output directory. Default dist.
  --format <all|rpm|deb|appimage>
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --version) version=${2:-}; shift 2 ;;
    --binary) binary=${2:-}; shift 2 ;;
    --wgpu-lib) wgpu_lib=${2:-}; shift 2 ;;
    --out) out=${2:-}; shift 2 ;;
    --format) formats=${2:-}; shift 2 ;;
    --help|-h) usage; exit 0 ;;
    *) printf 'unknown option: %s\n' "$1" >&2; usage; exit 2 ;;
  esac
done

[ -n "$version" ] || version=$(sed -n 's/.*VERSION_TRIPLE: str = "\([^"]*\)".*/\1/p' "$repo_root/args.blood" | head -1)
[ -n "$version" ] || { printf 'unable to detect version\n' >&2; exit 1; }
[ -x "$binary" ] || { printf 'binary is missing or not executable: %s\n' "$binary" >&2; exit 1; }

if [ -z "$wgpu_lib" ]; then
  for candidate in \
    /usr/local/lib/libwgpu_native.so \
    "$HOME/.local/wgpu-native/lib/libwgpu_native.so" \
    "$HOME/.local/lib/libwgpu_native.so"; do
    if [ -e "$candidate" ]; then
      wgpu_lib="$candidate"
      break
    fi
  done
fi
[ -n "$wgpu_lib" ] && [ -e "$wgpu_lib" ] || { printf 'libwgpu_native.so not found. Pass --wgpu-lib.\n' >&2; exit 1; }

stage="$out/stage-$version"
runtime="$stage/usr/lib/prompt"
bin="$stage/usr/bin"
share="$stage/usr/share"
rm -rf "$stage"
mkdir -p "$bin" "$runtime" "$share/applications" "$share/icons/hicolor" "$share/metainfo"

install -m755 "$binary" "$bin/prompt"
install -m644 "$wgpu_lib" "$runtime/libwgpu_native.so"
sed 's|^Exec=prompt$|Exec=prompt|' "$repo_root/packaging/linux/com.rupeshkafle.Prompt.desktop" > "$share/applications/com.rupeshkafle.Prompt.desktop"
cp -Rf "$repo_root/packaging/linux/icons/hicolor/." "$share/icons/hicolor"
install -m644 "$repo_root/packaging/linux/com.rupeshkafle.Prompt.appdata.xml" "$share/metainfo/com.rupeshkafle.Prompt.appdata.xml"
mkdir -p "$stage/usr/share/doc/prompt-terminal"
install -m644 "$repo_root/LICENSE" "$stage/usr/share/doc/prompt-terminal/copyright"
install -m644 "$repo_root/LICENSES/BLOOD-MIT.txt" "$stage/usr/share/doc/prompt-terminal/BLOOD-MIT.txt"
install -m644 "$repo_root/README.md" "$stage/usr/share/doc/prompt-terminal/README.md"

if command -v patchelf >/dev/null 2>&1; then
  patchelf --set-rpath '$ORIGIN/../lib/prompt:$ORIGIN:/usr/local/lib' "$bin/prompt"
else
  printf 'warning: patchelf not found; packaged binary keeps its build rpath\n' >&2
fi

want() {
  case "$formats" in
    all) return 0 ;;
    *"$1"*) return 0 ;;
    *) return 1 ;;
  esac
}

build_rpm() {
  command -v rpmbuild >/dev/null 2>&1 || { printf 'rpmbuild is required for --format rpm\n' >&2; return 1; }
  rpmbuild -bb \
    --define "_topdir $out/rpmbuild" \
    --define "prompt_version $version" \
    --define "prompt_stage $stage" \
    "$repo_root/packaging/linux/prompt.spec"
}

build_deb() {
  command -v dpkg-deb >/dev/null 2>&1 || { printf 'dpkg-deb is required for --format deb\n' >&2; return 1; }
  deb_root="$out/deb-$version"
  rm -rf "$deb_root"
  mkdir -p "$deb_root/DEBIAN"
  cp -R "$stage/usr" "$deb_root/usr"
  cat > "$deb_root/DEBIAN/control" <<EOF
Package: prompt-terminal
Version: $version
Section: utils
Priority: optional
Architecture: amd64
Depends: libc6, libglib2.0-0, libdbus-1-3, libwayland-client0, libxcb1, libxkbcommon0, libfontconfig1, libfreetype6, libharfbuzz0b, libvulkan1
Maintainer: Rupesh Kafle <rupeshkafle@gmail.com>
Homepage: https://github.com/rupeshkafle/prompt-terminal
Description: Warp-inspired native terminal built with Blood
 Prompt is a native Linux terminal prototype with PTY sessions, tabs, split panes,
 command palette, settings, themes, shell integration, and desktop integration.
EOF
  dpkg-deb --root-owner-group --build "$deb_root" "$out/prompt-terminal_${version}_amd64.deb"
}

build_appimage() {
  command -v appimagetool >/dev/null 2>&1 || { printf 'appimagetool is required for --format appimage\n' >&2; return 1; }
  appdir="$out/AppDir"
  rm -rf "$appdir"
  cp -R "$stage" "$appdir"
  cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
here="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
export LD_LIBRARY_PATH="$here/usr/lib/prompt:${LD_LIBRARY_PATH:-}"
exec "$here/usr/bin/prompt" "$@"
EOF
  chmod +x "$appdir/AppRun"
  cp "$repo_root/packaging/linux/icons/hicolor/256x256/apps/prompt.png" "$appdir/.DirIcon"
  cp "$repo_root/packaging/linux/com.rupeshkafle.Prompt.desktop" "$appdir/com.rupeshkafle.Prompt.desktop"
  ARCH=x86_64 appimagetool "$appdir" "$out/prompt-$version-x86_64.AppImage"
}

mkdir -p "$out"
want rpm && build_rpm
want deb && build_deb
want appimage && build_appimage

printf 'package outputs written under %s\n' "$out"
