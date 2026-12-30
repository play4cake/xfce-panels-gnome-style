#!/usr/bin/env bash
# EN: xfce-panels-gnome-style / apply.sh: puts the config files of this repo onto an Xfce desktop and can
#   take them off again.
#   It does NOT install packages and does NOT download anything: the packages you need are
#   listed in packages.txt and in the README, `./apply.sh check` tells you which are missing.
#
#     ./apply.sh check                 report what is installed / applied, change nothing
#     ./apply.sh apply [options]       copy the configs, set the xfconf/dconf values
#     ./apply.sh restore               put everything back as it was before the first apply
#
#   Runs as the desktop user (no root), inside the graphical session.
# RU: xfce-panels-gnome-style / apply.sh: ставит настройки из этого репо на рабочий стол Xfce и умеет
#   убрать их обратно.
#   Пакеты НЕ устанавливает и ничего НЕ скачивает: нужные пакеты перечислены
#   в packages.txt и в README, `./apply.sh check` покажет, каких не хватает.
#
#     ./apply.sh check                 показать, что установлено и применено, ничего не менять
#     ./apply.sh apply [параметры]     скопировать настройки, задать значения xfconf/dconf
#     ./apply.sh restore               вернуть всё как было до первого apply
#
#   Запускается от пользователя рабочего стола (не root), внутри графического сеанса.
set -Eeuo pipefail

HERE=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)
PROJECT="xfce-panels-gnome-style"
THEME="Tokyonight-Orange-Dark"
ICONS="Papirus-Dark"
ALL_MODULES="gpanel panel dock terminal theme vscode"
DEFAULT_MODULES="$ALL_MODULES"

STATE="${XDG_STATE_HOME:-$HOME/.local/state}/$PROJECT"
GPANEL="$HOME/.local/bin/gpanel"

DRY_RUN=0 NO_SESSION=0 ONLY="" SKIP="" DOCK="minimal" CENTER_X="" CMD=""

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '    \033[32mok\033[0m %s\n' "$*"; }
warn() { printf '    \033[33mwarn\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

usage() {
  cat <<EOF
Usage: ./apply.sh check|apply|restore [options]

  --only LIST      comma-separated modules (default: all of them)
  --skip LIST      comma-separated modules to leave out
  --dock PRESET    dock launchers: minimal (default), author, or a path to your own preset folder
  --center-x N     panel centre in px (default: half of the screen width)
  --dry-run        print what would be done, change nothing
  --no-session     copy files only, do not touch xfconf/dconf and do not restart the panel/dock
  -h, --help       this help

Modules:
  gpanel    genmon scripts -> ~/.local/bin/gpanel
  panel     top panel layout (xfce4-panel-profiles load)
  dock      Plank: full-width transparent dock, theme, launchers ("Show Applications" button)
  terminal  xfce4-terminal colours (Tokyo Night)
  theme     use $THEME + $ICONS (they must already be installed), gtk-4.0 links, Whisker CSS fix
  vscode    merge the Tokyo Night + orange colour keys into VS Code settings.json (if VS Code was ever started)

The previous state is saved to $STATE
EOF
}

# --- helpers · мелочи ---
run() { if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] %s\n' "$*"; else "$@"; fi; }

have_session() {
  [ "$NO_SESSION" = 0 ] && command -v xfconf-query >/dev/null 2>&1 && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]
}

xfq_get() { xfconf-query -c "$1" -p "$2" 2>/dev/null || true; }

# EN: previous.tsv: KIND<TAB>KEY<TAB>VALUE, the first record wins (the state before our first apply)
# RU: previous.tsv: ВИД<TAB>КЛЮЧ<TAB>ЗНАЧЕНИЕ, остаётся первая запись (состояние до нашего первого apply)
state_record() {
  [ "$DRY_RUN" = 1 ] && return 0
  mkdir -p "$STATE"; touch "$STATE/previous.tsv"
  awk -F'\t' -v k="$1" -v p="$2" '$1==k && $2==p {f=1} END{exit !f}' "$STATE/previous.tsv" && return 0
  printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$STATE/previous.tsv"
}

# EN: xfq_apply CHANNEL PROP TYPE VALUE   (creates the property if it does not exist yet)
# RU: xfq_apply КАНАЛ СВОЙСТВО ТИП ЗНАЧЕНИЕ   (создаёт свойство, если его ещё нет)
xfq_apply() {
  local cur; cur=$(xfq_get "$1" "$2")
  [ "$cur" = "$4" ] && return 0
  state_record xfconf "$1:$2" "$cur"
  run sh -c 'xfconf-query -c "$1" -p "$2" -s "$4" 2>/dev/null || xfconf-query -c "$1" -p "$2" -n -t "$3" -s "$4"' _ "$1" "$2" "$3" "$4"
}

# EN: Copy a repo file to DST, filling in the @placeholders@. An existing different file is backed up once.
# RU: Копирует файл репо в DST и подставляет @метки@. Существующий другой файл один раз сохраняется в копию.
render() {
  sed -e "s#@HOME@#$HOME#g" -e "s#@GPANEL@#$GPANEL#g" -e "s#@CENTER_X@#$CENTER_X#g" \
      -e "s#@DOCK_ITEMS@#${DOCK_ITEMS:-}#g" "$1"
}
put() {  # arguments: SRC DST [MODE] · аргументы: ИСТОЧНИК НАЗНАЧЕНИЕ [ПРАВА]
  local src=$1 dst=$2 mode=${3:-644} tmp
  tmp=$(mktemp)
  render "$src" > "$tmp"
  if [ -f "$dst" ] && cmp -s "$tmp" "$dst"; then rm -f "$tmp"; return 0; fi
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] install %s -> %s\n' "${src#"$HERE"/}" "$dst"; rm -f "$tmp"; return 0; fi
  mkdir -p "$(dirname "$dst")" "$STATE"
  if [ -e "$dst" ]; then
    if [ ! -e "$STATE/backup$dst" ]; then mkdir -p "$STATE/backup$(dirname "$dst")"; cp -a "$dst" "$STATE/backup$dst"; fi
  else
    grep -qxF "$dst" "$STATE/created.list" 2>/dev/null || echo "$dst" >> "$STATE/created.list"
  fi
  chmod "$mode" "$tmp"; mv -f "$tmp" "$dst"
  CHANGED=$((CHANGED + 1))
}

# EN: Managed text block (idempotent): block_set FILE MARKER CONTENT_FILE
# RU: Управляемый блок текста (можно повторять): block_set ФАЙЛ МЕТКА ФАЙЛ_С_ТЕКСТОМ
block_set() {
  local f=$1 m=$2 c=$3
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] managed block "%s" in %s\n' "$m" "$f"; return 0; fi
  mkdir -p "$(dirname "$f")" "$STATE"
  if [ -f "$f" ] && [ ! -e "$STATE/backup$f" ] && ! grep -q ">>> $m >>>" "$f"; then
    mkdir -p "$STATE/backup$(dirname "$f")"; cp -a "$f" "$STATE/backup$f"
  fi
  [ -e "$f" ] || { touch "$f"; echo "$f" >> "$STATE/created.list"; }
  sed -i "/>>> $m >>>/,/<<< $m <<</d" "$f"
  { printf '/* >>> %s >>> (managed by %s, do not edit inside) */\n' "$m" "$PROJECT"; cat "$c"; printf '/* <<< %s <<< */\n' "$m"; } >> "$f"
}

screen_width() {
  local w=""
  w=$(xdotool getdisplaygeometry 2>/dev/null | cut -d' ' -f1 || true)
  [ -n "$w" ] || w=$(xrandr --current 2>/dev/null | sed -n 's/.*current \([0-9]*\) x.*/\1/p' | head -1 || true)
  echo "${w:-2560}"
}

# EN: prints the folder of an installed GTK theme, empty if it is not installed
# RU: выводит папку установленной темы GTK, пусто, если темы нет
theme_dir() {
  local d
  for d in "$HOME/.themes" "$HOME/.local/share/themes" /usr/local/share/themes /usr/share/themes; do
    [ -d "$d/$1/gtk-3.0" ] && { echo "$d/$1"; return 0; }
  done
  return 0
}
icon_installed() {
  local d
  for d in "$HOME/.icons" "$HOME/.local/share/icons" /usr/local/share/icons /usr/share/icons; do
    [ -d "$d/$1" ] && return 0
  done
  return 1
}

pkg_ok() { dpkg-query -W -f='${db:Status-Abbrev}' "$1" 2>/dev/null | grep -q '^ii'; }

panel_running() { pgrep -u "$(id -u)" -x xfce4-panel >/dev/null; }
plank_running() { pgrep -u "$(id -u)" -x plank >/dev/null; }

start_detached() { setsid -f "$@" >/dev/null 2>&1 < /dev/null; }

ensure_panel() {
  [ "$DRY_RUN" = 1 ] && return 0
  local _; for _ in 1 2 3 4 5 6; do panel_running && return 0; sleep 1; done
  start_detached xfce4-panel; sleep 2
  panel_running && ok "xfce4-panel started" || warn "xfce4-panel is not running - start it from the session"
}

restart_plank() {
  command -v plank >/dev/null 2>&1 || { warn "plank is not installed"; return 0; }
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] restart plank\n'; return 0; fi
  pkill -u "$(id -u)" -x plank 2>/dev/null || true; sleep 1
  start_detached plank; sleep 2
  plank_running && ok "plank restarted" || warn "plank is not running - start it from the session"
}

# --- gpanel scripts · скрипты gpanel ---
m_gpanel() {
  local f
  for f in "$HERE"/config/gpanel/*; do put "$f" "$GPANEL/$(basename "$f")" 755; done
  ok "genmon scripts -> $GPANEL"
}
c_gpanel() {
  local n=0 f
  for f in "$HERE"/config/gpanel/*; do [ -x "$GPANEL/$(basename "$f")" ] || n=$((n + 1)); done
  [ "$n" -eq 0 ] && ok "gpanel: scripts present" || warn "gpanel: $n script(s) missing in $GPANEL"
}

# --- panel · панель ---
m_panel() {
  m_gpanel
  have_session || { warn "no session / --no-session: panel layout not loaded"; return 0; }
  command -v xfce4-panel-profiles >/dev/null 2>&1 || { warn "xfce4-panel-profiles is not installed - panel layout skipped (see packages.txt)"; return 0; }
  [ -n "$CENTER_X" ] || CENTER_X=$(( $(screen_width) / 2 ))
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] xfce4-panel-profiles load (centre x=%s)\n' "$CENTER_X"; return 0; fi
  mkdir -p "$STATE"
  if [ ! -f "$STATE/panel-previous.tar.bz2" ]; then
    (cd /tmp && xfce4-panel-profiles save "$STATE/panel-previous.tar.bz2") >/dev/null 2>&1 \
      && ok "previous panel saved to $STATE/panel-previous.tar.bz2" || warn "could not save the previous panel"
  fi
  local tmp f; tmp=$(mktemp -d)
  for f in "$HERE"/config/panel/*; do render "$f" > "$tmp/$(basename "$f")"; done
  (cd "$tmp" && tar -cjf profile.tar.bz2 config.txt ./*.rc --transform 's#^\./##')
  (cd /tmp && xfce4-panel-profiles load "$tmp/profile.tar.bz2") >/dev/null 2>&1 || warn "xfce4-panel-profiles load returned an error"
  rm -rf "$tmp"
  ensure_panel
  ok "panel layout loaded (centre x=$CENTER_X)"
  [ "$(screen_width)" = 2560 ] || warn "the layout is tuned for a 2560 px wide screen: edit the margins in config/gpanel/spacer.sh, edge.sh and edge-right.sh to centre the clock (see README)"
}
c_panel() {
  have_session || { warn "panel: no session, cannot read the panel state"; return 0; }
  local ours cur
  ours=$(sed -n 's#^/panels/panel-1/plugin-ids ##p' "$HERE/config/panel/config.txt" | tr -c '0-9' ' ' | xargs)
  cur=$(xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids 2>/dev/null | grep -E '^[0-9]+$' | xargs || true)
  [ "$ours" = "$cur" ] && ok "panel: layout active" || warn "panel: layout not active"
}

# --- dock · док ---
m_dock() {
  local pdir
  if [ -d "$HERE/presets/dock-$DOCK" ]; then pdir="$HERE/presets/dock-$DOCK"; elif [ -d "$DOCK" ]; then pdir=$(cd "$DOCK" && pwd); else die "no such dock preset: $DOCK"; fi
  [ -f "$pdir/dock-items.txt" ] || die "$pdir/dock-items.txt is missing"
  DOCK_ITEMS="[$(sed "s/.*/'&'/" "$pdir/dock-items.txt" | paste -sd, - | sed "s/,/, /g")]"
  local f
  put "$HERE/config/plank/dock.theme" "$HOME/.local/share/plank/themes/Ubuntu-Dock/dock.theme"
  for f in "$pdir"/launchers/*.dockitem; do put "$f" "$HOME/.config/plank/dock1/launchers/$(basename "$f")"; done
  put "$HERE/config/applications/show-apps.desktop" "$HOME/.local/share/applications/show-apps.desktop"
  put "$HERE/config/plank/plank-autostart.desktop" "$HOME/.config/autostart/plank.desktop"
  ok "Plank theme Ubuntu-Dock, launchers (preset: ${pdir##*/}), Show Applications"
  have_session || { warn "no session / --no-session: Plank settings (dconf) not applied"; return 0; }
  command -v dconf >/dev/null 2>&1 || { warn "dconf is not installed - Plank settings skipped (see packages.txt)"; return 0; }
  local base=/net/launchpad/plank/docks/dock1 line k v cur ini; ini=$(mktemp)
  render "$HERE/config/plank/dock1.ini" > "$ini"
  while IFS= read -r line; do
    case $line in ''|'['*) continue ;; esac
    k=${line%%=*}; v=${line#*=}
    cur=$(dconf read "$base/$k" 2>/dev/null || true)
    [ "$cur" = "$v" ] || state_record dconf "$base/$k" "$cur"
  done < "$ini"
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] dconf load %s/\n' "$base"; else dconf load "$base/" < "$ini"; fi
  rm -f "$ini"
  restart_plank
}
c_dock() {
  [ -f "$HOME/.local/share/plank/themes/Ubuntu-Dock/dock.theme" ] && ok "dock: theme file present" || warn "dock: theme file missing"
  command -v plank >/dev/null 2>&1 || warn "dock: plank is not installed"
  if have_session && command -v dconf >/dev/null 2>&1; then
    [ "$(dconf read /net/launchpad/plank/docks/dock1/theme 2>/dev/null)" = "'Ubuntu-Dock'" ] && ok "dock: theme active" || warn "dock: theme not active"
  fi
}

# --- terminal · терминал ---
m_terminal() {
  put "$HERE/config/terminal/tokyo-night.theme" "$HOME/.local/share/xfce4/terminal/colorschemes/tokyo-night.theme"
  if have_session; then
    local p t v
    while IFS=$'\t' read -r p t v; do
      case $p in ''|\#*) continue ;; esac
      xfq_apply xfce4-terminal "$p" "$t" "$v"
    done < "$HERE/config/terminal/colors.list"
    ok "xfce4-terminal colours (open windows update live)"
  else
    warn "no session / --no-session: only the colour scheme file was installed (pick it in Preferences -> Colors)"
  fi
}
c_terminal() {
  have_session || return 0
  [ "$(xfq_get xfce4-terminal /color-background)" = "#1a1b26" ] && ok "terminal: Tokyo Night active" || warn "terminal: not active"
}

# --- theme · тема ---
m_theme() {
  local tdir; tdir=$(theme_dir "$THEME")
  if [ -z "$tdir" ]; then
    warn "theme $THEME is not installed - see 'GTK theme' in the README. Nothing changed in this module."
    return 0
  fi
  if have_session; then
    xfq_apply xsettings /Net/ThemeName string "$THEME"
    xfq_apply xfwm4 /general/theme string "$THEME"
    if icon_installed "$ICONS"; then xfq_apply xsettings /Net/IconThemeName string "$ICONS"; else warn "icon theme $ICONS is not installed (papirus-icon-theme) - icons unchanged"; fi
    ok "xsettings + xfwm4 -> $THEME"
  else
    warn "no session / --no-session: theme names not set"
  fi
  # EN: libadwaita / GTK4 apps read ~/.config/gtk-4.0
  # RU: приложения libadwaita / GTK4 читают ~/.config/gtk-4.0
  local g4="$HOME/.config/gtk-4.0" f
  if [ -d "$tdir/gtk-4.0" ]; then
    run mkdir -p "$g4"
    for f in assets gtk.css gtk-dark.css; do
      [ -e "$tdir/gtk-4.0/$f" ] || continue
      if [ -e "$g4/$f" ] && [ ! -L "$g4/$f" ] && [ "$DRY_RUN" = 0 ]; then
        mkdir -p "$STATE/backup$g4"; cp -a "$g4/$f" "$STATE/backup$g4/"; rm -rf "${g4:?}/$f"
      fi
      run ln -sfn "$tdir/gtk-4.0/$f" "$g4/$f"
    done
    ok "gtk-4.0 links -> $THEME"
  fi
  block_set "$HOME/.config/gtk-3.0/gtk.css" "$PROJECT whisker" "$HERE/config/gtk-3.0/whisker-fix.css"
  ok "Whisker CSS fix in ~/.config/gtk-3.0/gtk.css (restart the panel to see it)"
}
c_theme() {
  local tdir; tdir=$(theme_dir "$THEME")
  [ -n "$tdir" ] && ok "theme: $THEME installed" || warn "theme: $THEME not installed"
  icon_installed "$ICONS" && ok "theme: icons $ICONS installed" || warn "theme: icons $ICONS not installed"
  have_session || return 0
  [ "$(xfq_get xsettings /Net/ThemeName)" = "$THEME" ] && ok "theme: xsettings active" || warn "theme: xsettings is '$(xfq_get xsettings /Net/ThemeName)'"
  [ "$(xfq_get xfwm4 /general/theme)" = "$THEME" ] && ok "theme: xfwm4 active" || warn "theme: xfwm4 is '$(xfq_get xfwm4 /general/theme)'"
}

# --- VS Code colours · цвета VS Code ---
m_vscode() {
  local dst="$HOME/.config/Code/User/settings.json"
  if [ ! -d "$HOME/.config/Code" ]; then warn "VS Code settings folder not found - skipped"; return 0; fi
  if [ "$DRY_RUN" = 1 ]; then printf '    [dry-run] merge colour keys into %s\n' "$dst"; return 0; fi
  mkdir -p "$(dirname "$dst")" "$STATE"
  if [ -f "$dst" ] && [ ! -e "$STATE/backup$dst" ]; then mkdir -p "$STATE/backup$(dirname "$dst")"; cp -a "$dst" "$STATE/backup$dst"; fi
  [ -f "$dst" ] || { grep -qxF "$dst" "$STATE/created.list" 2>/dev/null || echo "$dst" >> "$STATE/created.list"; }
  python3 -I - "$dst" "$HERE/config/vscode/settings.json" <<'PY' || { warn "settings.json not merged (comments or trailing commas?) - merge config/vscode/settings.json by hand"; return 0; }
import json, os, re, sys
dst, src = sys.argv[1], sys.argv[2]
strip = lambda t: re.sub(r'^\s*//.*$', '', t, flags=re.M)
new = json.loads(strip(open(src, encoding="utf-8").read()))
cur = json.loads(strip(open(dst, encoding="utf-8").read()) or "{}") if os.path.exists(dst) else {}
cur["workbench.colorTheme"] = new["workbench.colorTheme"]
cur.setdefault("workbench.colorCustomizations", {}).update(new["workbench.colorCustomizations"])
with open(dst, "w", encoding="utf-8") as f:
    f.write(json.dumps(cur, indent=4, ensure_ascii=False) + "\n")
PY
  ok "VS Code: colour keys merged. The theme itself is the extension enkia.tokyo-night (install it from the Marketplace)"
}
c_vscode() {
  [ -d "$HOME/.config/Code" ] || { ok "vscode: not used here (skipped)"; return 0; }
  grep -q '"Tokyo Night"' "$HOME/.config/Code/User/settings.json" 2>/dev/null && ok "vscode: colour keys present" || warn "vscode: colour keys missing"
}

# --- packages (check only) · пакеты (только проверка) ---
c_packages() {
  command -v dpkg-query >/dev/null 2>&1 || { warn "packages: not a Debian-family system, check packages.txt by hand"; return 0; }
  local kind pkg miss=0 optmiss=0
  while read -r kind pkg _; do
    case $kind in ''|\#*) continue ;; esac
    pkg_ok "$pkg" && continue
    if [ "$kind" = required ]; then miss=$((miss + 1)); warn "package missing (required): $pkg"; else optmiss=$((optmiss + 1)); fi
  done < "$HERE/packages.txt"
  [ "$miss" -eq 0 ] && ok "packages: all required packages are installed" || warn "packages: $miss required missing - see 'Packages' in the README"
  [ "$optmiss" -eq 0 ] || ok "packages: $optmiss optional ones are not installed (packages.txt)"
}

# --- restore · возврат ---
do_restore() {
  [ -d "$STATE" ] || die "nothing to restore: $STATE does not exist (apply was never run)"
  log "restoring from $STATE"
  local kind key val ch pr
  if [ -f "$STATE/previous.tsv" ] && have_session; then
    while IFS=$'\t' read -r kind key val; do
      case $kind in
        xfconf)
          ch=${key%%:*}; pr=${key#*:}
          if [ -z "$val" ]; then run xfconf-query -c "$ch" -p "$pr" -r 2>/dev/null || true
          else run xfconf-query -c "$ch" -p "$pr" -s "$val" 2>/dev/null || true; fi ;;
        dconf)
          if [ -z "$val" ]; then run dconf reset "$key" || true; else run dconf write "$key" "$val" || true; fi ;;
      esac
    done < "$STATE/previous.tsv"
    ok "xfconf / dconf values restored"
  elif [ -f "$STATE/previous.tsv" ]; then
    warn "no session: xfconf/dconf values were NOT restored (run restore inside the session)"
  fi
  # EN: files we replaced come back, files we created go away
  # RU: заменённые нами файлы возвращаются, созданные нами удаляются
  local f
  if [ -d "$STATE/backup" ]; then
    while IFS= read -r -d '' f; do
      run mkdir -p "$(dirname "${f#"$STATE/backup"}")"
      run cp -a "$f" "${f#"$STATE/backup"}"
    done < <(find "$STATE/backup" \( -type f -o -type l \) -print0)
  fi
  if [ -f "$STATE/created.list" ]; then
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      run rm -f "$f"
      [ "$DRY_RUN" = 1 ] || rmdir "$(dirname "$f")" 2>/dev/null || true
    done < "$STATE/created.list"
  fi
  # EN: a gtk.css that only held our block is gone now; otherwise drop the block
  # RU: gtk.css, где был только наш блок, уже удалён; в остальных случаях убираем блок
  local css="$HOME/.config/gtk-3.0/gtk.css"
  [ -f "$css" ] && run sed -i "/>>> $PROJECT whisker >>>/,/<<< $PROJECT whisker <<</d" "$css"
  # EN: gtk-4.0 links we made (only symlinks pointing into a theme folder)
  # RU: ссылки gtk-4.0, которые сделали мы (только символические, ведущие в папку темы)
  local g4="$HOME/.config/gtk-4.0" l
  for l in assets gtk.css gtk-dark.css; do
    if [ -L "$g4/$l" ] && [ ! -e "$STATE/backup$g4/$l" ]; then run rm -f "$g4/$l"; fi
  done
  if [ -f "$STATE/panel-previous.tar.bz2" ] && have_session && command -v xfce4-panel-profiles >/dev/null 2>&1; then
    if [ "$DRY_RUN" = 0 ]; then (cd /tmp && xfce4-panel-profiles load "$STATE/panel-previous.tar.bz2") >/dev/null 2>&1 && ok "previous panel loaded" || warn "could not load the previous panel"; ensure_panel; fi
  fi
  if have_session; then restart_plank; fi
  [ "$DRY_RUN" = 1 ] || rm -rf "$STATE"
  log "restored."
}

# --- main part · основная часть ---
while [ $# -gt 0 ]; do
  case $1 in
    check|apply|restore) CMD=$1; shift ;;
    --only) ONLY=${2:?}; shift 2 ;;
    --skip) SKIP=${2:?}; shift 2 ;;
    --dock) DOCK=${2:?}; shift 2 ;;
    --center-x) CENTER_X=${2:?}; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    --no-session) NO_SESSION=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done
[ -n "$CMD" ] || { usage >&2; exit 2; }
[ "$(id -u)" -ne 0 ] || [ -n "${XPGS_ALLOW_ROOT:-}" ] || die "run as your desktop user, not as root (the files go to your home folder)"

MODULES=${ONLY//,/ }; MODULES=${MODULES:-$DEFAULT_MODULES}
for m in $MODULES; do [[ " $ALL_MODULES " == *" $m "* ]] || die "unknown module: $m"; done
for s in ${SKIP//,/ }; do MODULES=$(echo " $MODULES " | sed "s/ $s / /g"); done
CHANGED=0

case $CMD in
  restore) do_restore ;;
  check)
    log "$PROJECT: check for $USER ($HOME)"
    c_packages
    for m in $MODULES; do "c_$m"; done ;;
  apply)
    log "$PROJECT: apply for $USER ($HOME)$([ "$DRY_RUN" = 1 ] && echo ', DRY RUN')$([ "$NO_SESSION" = 1 ] && echo ', no session')"
    [ "$DRY_RUN" = 1 ] || have_session || [ "$NO_SESSION" = 1 ] || warn "no graphical session found: files are copied, xfconf/dconf values are not set"
    for m in $MODULES; do log "module: $m"; "m_$m"; done
    [ "$DRY_RUN" = 1 ] || log "done ($CHANGED file(s) written). Undo: ./apply.sh restore" ;;
esac
