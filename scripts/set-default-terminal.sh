#!/bin/sh
# Detect and optionally replace the user's default terminal with Prompt.
set -eu

ACTION="${1:---status}"
PROMPT_DESKTOP="${PROMPT_DESKTOP:-$HOME/.local/share/applications/com.rupeshkafle.Prompt.desktop}"
STATE_DIR="${STATE_DIR:-$HOME/.local/state/prompt}"
STATE_FILE="$STATE_DIR/default-terminal.env"
MIME='x-scheme-handler/terminal'

log() { printf '%s\n' "$*"; }
die() { printf 'prompt-default-terminal: %s\n' "$*" >&2; exit 1; }

read_os_release() {
  [ -r /etc/os-release ] || die '/etc/os-release is missing'
  . /etc/os-release
  DETECT_ID="${ID:-unknown}"
  DETECT_NAME="${NAME:-unknown}"
  DETECT_VERSION="${VERSION_ID:-unknown}"
}

detect_env() {
  read_os_release
  DETECT_OS="$DETECT_NAME ${DETECT_VERSION} ($DETECT_ID)"
  DETECT_DESKTOP="${XDG_CURRENT_DESKTOP:-${DESKTOP_SESSION:-unknown}}"
  if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    DETECT_DISPLAY='wayland'
  elif [ -n "${DISPLAY:-}" ]; then
    DETECT_DISPLAY='x11'
  else
    DETECT_DISPLAY="${XDG_SESSION_TYPE:-unknown}"
  fi
  DETECT_MIME="$(xdg-mime query default "$MIME" 2>/dev/null || true)"
  if gsettings list-keys org.gnome.desktop.default-applications.terminal 2>/dev/null | grep -qx exec; then
    DETECT_GNOME_EXEC="$(gsettings get org.gnome.desktop.default-applications.terminal exec 2>/dev/null || true)"
    DETECT_GNOME_EXEC_ARG="$(gsettings get org.gnome.desktop.default-applications.terminal exec-arg 2>/dev/null || true)"
    DETECT_GNOME_SCHEMA=1
  else
    DETECT_GNOME_SCHEMA=0
    DETECT_GNOME_EXEC=''
    DETECT_GNOME_EXEC_ARG=''
  fi
  case "$DETECT_DESKTOP" in
    *GNOME*|*gnome*) DETECT_BACKEND=gnome ;;
    *KDE*|*kde*|*Plasma*) DETECT_BACKEND=kde ;;
    *X-Cinnamon*|*cinnamon*|*Cinnamon*) DETECT_BACKEND=cinnamon ;;
    *XFCE*|*xfce*) DETECT_BACKEND=xfce ;;
    *) DETECT_BACKEND=generic ;;
  esac
}

status() {
  detect_env
  log "OS:      $DETECT_OS"
  log "Desktop: $DETECT_DESKTOP ($DETECT_BACKEND)"
  log "Session: $DETECT_DISPLAY"
  log "Prompt desktop: $PROMPT_DESKTOP"
  if [ -f "$PROMPT_DESKTOP" ]; then
    log 'Prompt installed: yes'
  else
    log 'Prompt installed: no'
    log 'Run: scripts/install-linux.sh'
  fi
  log "MIME $MIME: ${DETECT_MIME:-<empty>}"
  if [ "$DETECT_GNOME_SCHEMA" = 1 ]; then
    log "GNOME terminal exec: $DETECT_GNOME_EXEC"
    log "GNOME terminal arg:  $DETECT_GNOME_EXEC_ARG"
  fi
  if [ -f "$STATE_FILE" ]; then
    log "saved state: $STATE_FILE"
  fi
}

backup_state() {
  mkdir -p "$STATE_DIR"
  if [ ! -f "$STATE_FILE" ]; then
    {
      printf 'original_mime=%s\n' "$DETECT_MIME"
      printf 'original_gnome_exec=%s\n' "$DETECT_GNOME_EXEC"
      printf 'original_gnome_exec_arg=%s\n' "$DETECT_GNOME_EXEC_ARG"
    } > "$STATE_FILE"
    chmod 600 "$STATE_FILE"
  fi
}

apply() {
  [ -f "$PROMPT_DESKTOP" ] || die 'Prompt desktop file not installed. Run scripts/install-linux.sh first.'
  detect_env
  backup_state
  xdg-mime default com.rupeshkafle.Prompt.desktop "$MIME"
  if [ "$DETECT_GNOME_SCHEMA" = 1 ]; then
    gsettings set org.gnome.desktop.default-applications.terminal exec "prompt"
    gsettings set org.gnome.desktop.default-applications.terminal exec-arg "--cmd"
  fi
  detect_env
  log "Default terminal set to Prompt."
  log "MIME $MIME: ${DETECT_MIME:-<empty>}"
  log 'Some GNOME sessions cache app lists; log out/in if Prompt does not appear immediately.'
}

revert() {
  [ -f "$STATE_FILE" ] || die "No saved default-terminal state: $STATE_FILE"
  detect_env
  . "$STATE_FILE"
  if [ -n "${original_mime:-}" ]; then
    xdg-mime default "$original_mime" "$MIME"
  fi
  if [ "$DETECT_GNOME_SCHEMA" = 1 ] && [ -n "${original_gnome_exec:-}" ]; then
    gsettings set org.gnome.desktop.default-applications.terminal exec "$original_gnome_exec"
    gsettings set org.gnome.desktop.default-applications.terminal exec-arg "$original_gnome_exec_arg"
  fi
  log 'Original default terminal restored.'
}

case "$ACTION" in
  --status|status) status ;;
  --detect|detect) status ;;
  --apply|apply) apply ;;
  --revert|revert) revert ;;
  --help|-h|help)
    cat <<'EOF'
Usage: scripts/set-default-terminal.sh [--status|--apply|--revert]

  --status  Detect OS, desktop, current default terminal, and Prompt desktop state.
  --apply   Make Prompt the user default terminal. Saves the previous settings.
  --revert  Restore the previous default terminal from saved state.
EOF
    ;;
  *) die "unknown action: $ACTION" ;;
esac
