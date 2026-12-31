#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
bin="$repo_root/target/prompt"

if [ ! -x "$bin" ]; then
  echo "prompt binary not found: $bin" >&2
  echo "run: BLOOD_CC=\"$repo_root/scripts/wgpu-clang\" blood build -o target/prompt" >&2
  exit 1
fi

user_install() {
  prefix="${PREFIX:-$HOME/.local}"
  install -Dm755 "$bin" "$prefix/bin/prompt"
  sed "s|^Exec=prompt\$|Exec=$prefix/bin/prompt|" "$repo_root/packaging/linux/com.rupeshkafle.Prompt.desktop" > "$prefix/share/applications/com.rupeshkafle.Prompt.desktop"
  find "$repo_root/packaging/linux/icons/hicolor" -name 'prompt.png' -o -name 'prompt.svg' | while read -r icon; do
    rel=${icon#"$repo_root/packaging/linux/icons/hicolor/"}
    install -Dm644 "$icon" "$prefix/share/icons/hicolor/$rel"
  done
  install -Dm644 "$repo_root/packaging/linux/com.rupeshkafle.Prompt.appdata.xml" "$prefix/share/metainfo/com.rupeshkafle.Prompt.appdata.xml"
  update-desktop-database "$prefix/share/applications" 2>/dev/null || true
  gtk-update-icon-cache -f -t "$prefix/share/icons/hicolor" 2>/dev/null || true
  echo "Installed prompt to $prefix/bin/prompt"
  echo "Desktop entry: $prefix/share/applications/com.rupeshkafle.Prompt.desktop"
}

case "${INSTALL_MODE:-user}" in
  user) user_install ;;
  system)
    prefix="${PREFIX:-/usr/local}"
    install -Dm755 "$bin" "$prefix/bin/prompt"
    install -Dm644 "$repo_root/packaging/linux/com.rupeshkafle.Prompt.desktop" "$prefix/share/applications/com.rupeshkafle.Prompt.desktop"
    find "$repo_root/packaging/linux/icons/hicolor" -name 'prompt.png' -o -name 'prompt.svg' | while read -r icon; do
      rel=${icon#"$repo_root/packaging/linux/icons/hicolor/"}
      install -Dm644 "$icon" "$prefix/share/icons/hicolor/$rel"
    done
    install -Dm644 "$repo_root/packaging/linux/com.rupeshkafle.Prompt.appdata.xml" "$prefix/share/metainfo/com.rupeshkafle.Prompt.appdata.xml"
    update-desktop-database "$prefix/share/applications" 2>/dev/null || true
    gtk-update-icon-cache -f -t "$prefix/share/icons/hicolor" 2>/dev/null || true
    echo "Installed prompt to $prefix/bin/prompt"
    ;;
  *)
    echo "INSTALL_MODE must be user or system" >&2
    exit 2
    ;;
esac
