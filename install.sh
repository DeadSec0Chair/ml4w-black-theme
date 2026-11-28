#!/usr/bin/env bash
# ML4W Black - personal ML4W customization installer
# Usage: ./install.sh [install|restore] [-y]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="$HOME/.config"
DATA="$HOME/.local/share/ml4w-black"
BACKUP="$DATA/backup-original"
WAYBAR_THEME_DIR="ml4w-black"

# Everything this installer can touch (relative to $HOME).
TARGETS=(
  ".config/hypr/conf/windows"
  ".config/hypr/conf/decorations"
  ".config/quickshell/CustomTheme/Theme.qml"
  ".config/quickshell/StatusbarApp/StatusbarWindow.qml"
  ".config/ml4w-statusbar/config.json"
  ".config/waybar/themes/$WAYBAR_THEME_DIR"
)

if [[ -t 1 ]]; then
  G=$'\e[32m'; Y=$'\e[33m'; R=$'\e[31m'; C=$'\e[36m'; N=$'\e[0m'
else
  G=""; Y=""; R=""; C=""; N=""
fi
info() { printf '%s\n' "${C}::${N} $*"; }
ok()   { printf '%s\n' "${G}ok${N} $*"; }
warn() { printf '%s\n' "${Y}!!${N} $*"; }
err()  { printf '%s\n' "${R}xx${N} $*" >&2; }
die()  { err "$*"; exit 1; }

ASSUME_YES=0
HAS_QS=0
HAS_WAYBAR=0

confirm() {
  [[ "$ASSUME_YES" == 1 ]] && return 0
  local a
  read -r -p "$1 [y/N] " a || return 1
  [[ "$a" =~ ^[Yy]$ ]]
}

usage() {
  cat <<USAGE
ML4W Black installer

  ./install.sh              interactive menu
  ./install.sh install      back up the current setup, then install
  ./install.sh restore      restore everything to the original state
  -y, --yes                 do not ask for confirmation

The original state is backed up once, to:
  $BACKUP
USAGE
}

# ---------------------------------------------------------------- checks
check_ml4w() {
  info "Checking for ML4W..."
  local missing=0
  [[ -d "$CFG/ml4w" ]]                    || { err "~/.config/ml4w not found"; missing=1; }
  [[ -f "$CFG/hypr/conf/window.lua" ]]    || { err "~/.config/hypr/conf/window.lua not found"; missing=1; }
  [[ -d "$CFG/hypr/conf/windows" ]]       || { err "~/.config/hypr/conf/windows not found"; missing=1; }
  [[ -d "$CFG/hypr/conf/decorations" ]]   || { err "~/.config/hypr/conf/decorations not found"; missing=1; }
  if (( missing )); then
    die "ML4W was not detected. Install ML4W dotfiles first, then run this again."
  fi
  ok "ML4W detected"

  if [[ -f "$CFG/quickshell/StatusbarApp/StatusbarWindow.qml" && -d "$CFG/quickshell/CustomTheme" ]]; then
    HAS_QS=1
  else
    warn "Quickshell statusbar not found - skipping the quickshell part"
  fi
  if [[ -d "$CFG/waybar/themes" ]]; then
    HAS_WAYBAR=1
  else
    warn "~/.config/waybar/themes not found - skipping the waybar part"
  fi
  [[ -f "$REPO_DIR/files/quickshell/Theme.qml" && -f "$REPO_DIR/files/waybar/style.css" ]] \
    || die "Repo files are missing (files/ folder). Run the script from the cloned repo."
}

# ---------------------------------------------------------------- backup
make_backup() {
  if [[ -d "$BACKUP" ]]; then
    ok "Original backup already exists - keeping it ($BACKUP)"
    return
  fi
  info "Backing up the current setup..."
  local tmp="$BACKUP.tmp" t
  rm -rf "$tmp"
  mkdir -p "$tmp/files"
  : > "$tmp/absent.txt"
  for t in "${TARGETS[@]}"; do
    if [[ -e "$HOME/$t" ]]; then
      mkdir -p "$tmp/files/$(dirname "$t")"
      cp -a "$HOME/$t" "$tmp/files/$t"
    else
      echo "$t" >> "$tmp/absent.txt"
    fi
  done
  date > "$tmp/created"
  mv "$tmp" "$BACKUP"
  ok "Backup saved to $BACKUP"
}

# ---------------------------------------------------------------- install
install_hypr() {
  info "Hyprland: windows + decorations"
  local w="$CFG/hypr/conf/windows" d="$CFG/hypr/conf/decorations" f
  for f in default.lua border-2.lua border-2-reverse.lua; do
    if [[ ! -f "$w/$f" ]]; then warn "skipping missing $f"; continue; fi
    sed -i \
      -e 's/border_size = [0-9]*,/border_size = 1,/' \
      -e 's/^\( *\)active_border *=.*/\1active_border   = "rgb(c8c8d2)",/' \
      -e 's/^\( *\)inactive_border *=.*/\1inactive_border = "rgb(2a2a31)",/' \
      -e 's/gaps_in  = [0-9]*,/gaps_in  = 5,/' \
      -e 's/gaps_out = [0-9]*,/gaps_out = 10,/' \
      "$w/$f"
  done
  for f in "$d"/*.lua; do
    [[ -f "$f" ]] || continue
    sed -i 's/rounding = 10,/rounding = 0,/' "$f"
  done
  ok "border 1px, gaps 5/10, square corners"
}

install_quickshell() {
  info "Quickshell: static black theme + statusbar gap"
  install -Dm644 "$REPO_DIR/files/quickshell/Theme.qml" "$CFG/quickshell/CustomTheme/Theme.qml"
  # Keep the bar's reserved gap equal to Hyprland's gaps_out (10).
  sed -i 's/windowGap: [0-9]*$/windowGap: 10/' "$CFG/quickshell/StatusbarApp/StatusbarWindow.qml"
  local sc="$CFG/ml4w-statusbar/config.json"
  if [[ -f "$sc" ]] && grep -q '"radius"' "$sc"; then
    sed -i 's/\("radius"[[:space:]]*:[[:space:]]*\)[0-9]*/\10/' "$sc"
    ok "statusbar corners squared"
  else
    warn "no \"radius\" in ~/.config/ml4w-statusbar/config.json - set pill.radius to 0 by hand if you want square corners"
  fi
  ok "Theme.qml installed"
}

install_waybar() {
  info "Waybar: installing theme 'Black Minimal'"
  local dest="$CFG/waybar/themes/$WAYBAR_THEME_DIR"
  mkdir -p "$dest"
  install -m644 "$REPO_DIR/files/waybar/"{config,config.sh,style.css} "$dest/"
  ok "installed to $dest"
}

reload_all() {
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl reload >/dev/null 2>&1 && ok "Hyprland reloaded" || true
  fi
  if pgrep -x qs >/dev/null 2>&1 || pgrep -x quickshell >/dev/null 2>&1; then
    pkill -x qs 2>/dev/null || true
    pkill -x quickshell 2>/dev/null || true
    sleep 1
    qs -d >/dev/null 2>&1 && ok "Quickshell restarted" || warn "Could not restart quickshell - run: qs -d"
  fi
}

do_install() {
  check_ml4w
  confirm "Install ML4W Black? (your current setup is backed up first)" || { echo "Cancelled."; return; }
  make_backup
  install_hypr
  (( HAS_QS ))     && install_quickshell
  (( HAS_WAYBAR )) && install_waybar
  reload_all
  echo
  ok "Done."
  (( HAS_WAYBAR )) && echo "   Waybar: pick 'Black Minimal' in the ML4W theme switcher (SUPER+CTRL+T)."
  echo "   Undo everything any time with: ./install.sh restore"
}

# ---------------------------------------------------------------- restore
do_restore() {
  [[ -d "$BACKUP" ]] || die "No backup found at $BACKUP - nothing to restore."
  warn "If you are using the 'Black Minimal' waybar theme, switch to another theme first (SUPER+CTRL+T)."
  confirm "Restore everything to the original state?" || { echo "Cancelled."; return; }
  local t
  for t in "${TARGETS[@]}"; do
    [[ -n "$t" ]] || continue
    if grep -qxF "$t" "$BACKUP/absent.txt"; then
      rm -rf "${HOME:?}/$t"
      ok "removed $t (did not exist originally)"
    elif [[ -e "$BACKUP/files/$t" ]]; then
      rm -rf "${HOME:?}/$t"
      mkdir -p "$(dirname "$HOME/$t")"
      cp -a "$BACKUP/files/$t" "$HOME/$t"
      ok "restored $t"
    fi
  done
  reload_all
  echo
  ok "Everything restored. The backup is kept in $BACKUP"
}

# ---------------------------------------------------------------- main
ACTION=""
for a in "$@"; do
  case "$a" in
    -y|--yes)        ASSUME_YES=1 ;;
    install|restore) ACTION="$a" ;;
    -h|--help|help)  usage; exit 0 ;;
    *)               usage; die "Unknown option: $a" ;;
  esac
done

if [[ -z "$ACTION" ]]; then
  echo "ML4W Black"
  echo "  1) Install"
  echo "  2) Restore everything"
  echo "  3) Quit"
  read -r -p "> " c
  case "$c" in
    1) ACTION=install ;;
    2) ACTION=restore ;;
    *) exit 0 ;;
  esac
fi

case "$ACTION" in
  install) do_install ;;
  restore) do_restore ;;
esac
