#!/usr/bin/env bash
# EN: xfce-panels-gnome-style / install-deps.sh: fetches everything the configs need on an Xfce desktop:
#   the apt packages from packages.txt and the GTK theme (built from a pinned commit of
#   Tokyonight-GTK-Theme). Run it once, as root, then run ./apply.sh apply as your desktop user.
#
#     sudo ./install-deps.sh [--dry-run] [--check] [--no-theme] [--vscode] [--optional] [--force]
# RU: xfce-panels-gnome-style / install-deps.sh: ставит всё, что нужно настройкам на рабочем столе Xfce:
#   пакеты apt из packages.txt и тему GTK (собирается из закреплённого коммита
#   Tokyonight-GTK-Theme). Запустите один раз от root, затем ./apply.sh apply от своего пользователя.
#
#     sudo ./install-deps.sh [--dry-run] [--check] [--no-theme] [--vscode] [--optional] [--force]
set -Eeuo pipefail

HERE=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
THEME="Tokyonight-Orange-Dark"
THEME_REPO="https://github.com/Fausto-Korpsvart/Tokyonight-GTK-Theme.git"
# EN: pinned: same look on every install
# RU: закреплён: одинаковый вид при каждой установке
THEME_COMMIT="6c340e058e84c1975a038a8e5d1e384477225dc0"
MARK=".xfce-panels-gnome-style-commit"
DRY_RUN=0 CHECK=0 NO_THEME=0 VSCODE=0 OPTIONAL=0 FORCE=0

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '    \033[32mok\033[0m %s\n' "$*"; }
warn() { printf '    \033[33mwarn\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }
run()  { if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] %s\n' "$*"; else "$@"; fi; }

usage() {
  cat <<USAGE
Usage: sudo ./install-deps.sh [options]

  --check       only report what is missing, change nothing
  --dry-run     print what would be done, change nothing
  --no-theme    skip the GTK theme (packages only)
  --optional    also install the optional packages from packages.txt
  --vscode      install the VS Code extension enkia.tokyo-night (as the desktop user, needs 'code')
  --force       run even if this does not look like an Xfce system, rebuild the theme
  -h, --help    this help

Debian family only (MX Linux, Debian, Ubuntu/Xubuntu): packages come from apt.
USAGE
}

while [ $# -gt 0 ]; do
  case $1 in
    --check) CHECK=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --no-theme) NO_THEME=1 ;;
    --optional) OPTIONAL=1 ;;
    --vscode) VSCODE=1 ;;
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown option: $1" ;;
  esac
  shift
done

# --- is this an Xfce system we can work on? · это система с Xfce, с которой можно работать? ---
command -v apt-get >/dev/null 2>&1 || die "apt-get not found: this script is for Debian-family systems. Install the packages from packages.txt by hand."
is_xfce() {
  case "${XDG_CURRENT_DESKTOP:-}:${DESKTOP_SESSION:-}" in *[Xx][Ff][Cc][Ee]*) return 0 ;; esac
  dpkg-query -W -f='${db:Status-Abbrev}' xfce4-session 2>/dev/null | grep -q '^ii'
}
if ! is_xfce && [ "$FORCE" = 0 ]; then
  die "this does not look like an Xfce system (no xfce4-session). Use --force if you know what you are doing."
fi
[ "$CHECK" = 1 ] || [ "$DRY_RUN" = 1 ] || [ "$(id -u)" -eq 0 ] || die "run as root: sudo ./install-deps.sh"

pkg_ok() { dpkg-query -W -f='${db:Status-Abbrev}' "$1" 2>/dev/null | grep -q '^ii'; }

# --- packages · пакеты ---
log "packages from packages.txt"
want=() missing=()
while read -r kind pkg _; do
  case $kind in
    required) want+=("$pkg") ;;
    theme)    [ "$NO_THEME" = 1 ] || want+=("$pkg") ;;
    optional) [ "$OPTIONAL" = 1 ] && want+=("$pkg") ;;
  esac
done < <(grep -vE '^\s*(#|$)' "$HERE/packages.txt")
for p in "${want[@]}"; do pkg_ok "$p" || missing+=("$p"); done
if [ ${#missing[@]} -eq 0 ]; then
  ok "all ${#want[@]} packages present"
elif [ "$CHECK" = 1 ]; then
  warn "missing: ${missing[*]}"
else
  run env DEBIAN_FRONTEND=noninteractive apt-get update -qq
  # EN: install one by one if the batch fails, so one unknown name does not block the rest
  # RU: если общая установка не прошла, ставим по одному: одно неизвестное имя не мешает остальным
  run env DEBIAN_FRONTEND=noninteractive apt-get install -y "${missing[@]}" || {
    warn "batch install failed, trying one by one"
    for p in "${missing[@]}"; do run env DEBIAN_FRONTEND=noninteractive apt-get install -y "$p" || warn "could not install $p"; done
  }
fi

# --- GTK theme · тема GTK ---
if [ "$NO_THEME" = 0 ]; then
  log "GTK theme $THEME"
  dir=/usr/share/themes/$THEME
  if [ -d "$dir/gtk-3.0" ] && [ "$FORCE" = 0 ] && [ "$(cat "$dir/$MARK" 2>/dev/null)" = "$THEME_COMMIT" ]; then
    ok "$THEME already installed at pinned commit ${THEME_COMMIT:0:8}"
  elif [ "$CHECK" = 1 ]; then
    warn "$THEME is not installed (or not at the pinned commit)"
  elif [ "$DRY_RUN" = 1 ]; then
    printf '    [dry-run] build %s from %s @ %s\n' "$THEME" "$THEME_REPO" "${THEME_COMMIT:0:8}"
  else
    for c in git sassc; do command -v "$c" >/dev/null 2>&1 || die "$c is needed to build the theme (rerun without --no-theme so packages.txt installs it)"; done
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    git -C "$tmp" init -q
    git -C "$tmp" fetch -q --depth 1 "$THEME_REPO" "$THEME_COMMIT" || die "cannot fetch $THEME_REPO @ $THEME_COMMIT"
    git -C "$tmp" checkout -q FETCH_HEAD
    touch "$tmp/.start"
    # EN: The upstream installer ends with "xfce4-panel -r", which fails without a display although
    #   the theme is already built, so success is judged by fresh output files, not by the exit code.
    # RU: Установщик темы в конце вызывает "xfce4-panel -r": без экрана эта команда падает, хотя
    #   тема уже собрана, поэтому успех определяется по свежим файлам, а не по коду выхода.
    (cd "$tmp/themes" && ./install.sh -d /usr/share/themes -t orange -c dark) >"$tmp/build.log" 2>&1 || true
    if [ -n "$(find "$dir/gtk-3.0/gtk.css" -newer "$tmp/.start" 2>/dev/null)" ]; then
      echo "$THEME_COMMIT" > "$dir/$MARK"
      ok "installed $dir"
    else
      tail -20 "$tmp/build.log" >&2; die "theme build failed"
    fi
  fi
fi

# --- VS Code extension (optional) · расширение VS Code (необязательно) ---
if [ "$VSCODE" = 1 ]; then
  log "VS Code extension"
  desk=${SUDO_USER:-}
  if ! command -v code >/dev/null 2>&1; then warn "VS Code ('code') not found - skipped"
  elif [ -z "$desk" ] || [ "$desk" = root ]; then warn "run through sudo from your own account so the extension goes to your profile - skipped"
  elif [ "$CHECK" = 1 ]; then runuser -u "$desk" -- code --list-extensions 2>/dev/null | grep -qx enkia.tokyo-night && ok "extension present" || warn "extension missing"
  else run runuser -u "$desk" -- code --install-extension enkia.tokyo-night --force >/dev/null 2>&1 && ok "enkia.tokyo-night" || warn "extension install failed (offline?)"; fi
fi

[ "$CHECK" = 1 ] || [ "$DRY_RUN" = 1 ] || log "done. Next, as your desktop user: ./apply.sh apply"
