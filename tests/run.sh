#!/usr/bin/env bash
# EN: apply.sh against a throw-away HOME with stub xfconf/dconf/panel tools. Touches nothing real.
# RU: apply.sh во временном HOME с заглушками xfconf, dconf и панели. Настоящие настройки не трогаются.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export STUB_DIR="$tmp/stub" HOME="$tmp/home" XDG_STATE_HOME="$tmp/home/.local/state"
mkdir -p "$STUB_DIR" "$HOME"
fail() { echo "FAIL: $*" >&2; exit 1; }
want() { [ -e "$1" ] || fail "missing $1"; }
eq()   { [ "$1" = "$2" ] || fail "$3: got '$1', want '$2'"; }

echo "== syntax"
for f in apply.sh install-deps.sh config/gpanel/*.sh tests/*.sh tools/*.sh; do bash -n "$f"; done
python3 -I -m py_compile config/gpanel/weather.py; rm -rf config/gpanel/__pycache__

echo "== files only (--no-session)"
./apply.sh apply --no-session >/dev/null
want "$HOME/.local/bin/gpanel/vitals.sh"; [ -x "$HOME/.local/bin/gpanel/vitals.sh" ] || fail "scripts must be executable"
want "$HOME/.local/share/plank/themes/Ubuntu-Dock/dock.theme"
want "$HOME/.config/plank/dock1/launchers/thunar.dockitem"
want "$HOME/.local/share/xfce4/terminal/colorschemes/tokyo-night.theme"
eq "$(ls "$HOME/.config/plank/dock1/launchers" | wc -l)" 5 "minimal dock launchers"
out=$(./apply.sh apply --no-session); grep -q "0 file(s) written" <<<"$out" || fail "second apply must change nothing"
./apply.sh restore >/dev/null
[ ! -e "$HOME/.local/bin/gpanel/vitals.sh" ] || fail "restore must remove created files"
[ ! -d "$XDG_STATE_HOME/xfce-panels-gnome-style" ] || fail "restore must drop the state folder"

echo "== full run with stubs"
export PATH="$PWD/tests/stubs:$PATH" DBUS_SESSION_BUS_ADDRESS=unix:path=/nonexistent
mkdir -p "$HOME/.themes/Tokyonight-Orange-Dark/gtk-3.0" "$HOME/.themes/Tokyonight-Orange-Dark/gtk-4.0" "$HOME/.icons/Papirus-Dark"
: > "$HOME/.themes/Tokyonight-Orange-Dark/gtk-4.0/gtk.css"
mkdir -p "$HOME/.config/gtk-3.0"; echo "/* mine */" > "$HOME/.config/gtk-3.0/gtk.css"
mkdir -p "$STUB_DIR/xfconf/xsettings/Net"; echo Yaru > "$STUB_DIR/xfconf/xsettings/Net/ThemeName"
./apply.sh apply --dock author >/dev/null
eq "$(cat "$STUB_DIR/xfconf/xsettings/Net/ThemeName")" Tokyonight-Orange-Dark "theme set"
eq "$(cat "$STUB_DIR/xfconf/xfce4-terminal/color-background")" "#1a1b26" "terminal colour"
eq "$(cat "$STUB_DIR/dconf/net/launchpad/plank/docks/dock1/theme")" "'Ubuntu-Dock'" "plank theme"
grep -q "'spotify_spotify.dockitem'" "$STUB_DIR/dconf/net/launchpad/plank/docks/dock1/dock-items" || fail "author dock items"
eq "$(cat "$STUB_DIR/panel.log")" load "panel profile loaded"
mkdir "$tmp/prof"; tar -xjf "$STUB_DIR/loaded-profile.tar.bz2" -C "$tmp/prof"
grep -q "x=1280;y=16" "$tmp/prof/config.txt" || fail "panel centre not filled in"
! grep -rq '@[A-Z_]*@' "$tmp/prof" || fail "unfilled placeholder in the panel profile"
grep -q "$HOME/.local/bin/gpanel/vitals.sh" "$tmp/prof/genmon-3.rc" || fail "genmon path"
grep -q "xfce-panels-gnome-style whisker" "$HOME/.config/gtk-3.0/gtk.css" || fail "whisker block"
./apply.sh check >/dev/null 2>&1 || true
out=$(./apply.sh apply --dock author); grep -q "0 file(s) written" <<<"$out" || fail "second full apply must change nothing"
./apply.sh restore >/dev/null
eq "$(cat "$STUB_DIR/xfconf/xsettings/Net/ThemeName")" Yaru "theme restored"
[ ! -e "$STUB_DIR/xfconf/xfce4-terminal/color-background" ] || fail "terminal colour must be reset"
eq "$(cat "$HOME/.config/gtk-3.0/gtk.css")" "/* mine */" "gtk.css restored"
[ ! -L "$HOME/.config/gtk-4.0/gtk.css" ] || fail "gtk-4.0 link must go"

echo "== errors"
! ./apply.sh apply --only nonsense >/dev/null 2>&1 || fail "unknown module must fail"
! ./apply.sh apply --dock no-such --only dock >/dev/null 2>&1 || fail "unknown dock preset must fail"

echo "== no personal data in the shipped weather/panel config"
grep -qF "/plugins/plugin-9/location/name 'Berlin, Germany'" config/panel/config.txt || fail "the weather place is not the neutral example"

echo "== gpanel scripts run"
for s in vitals net uptime; do
  out=$(XDG_RUNTIME_DIR="$tmp" LC_ALL=en_US.UTF-8 bash "config/gpanel/$s.sh" 2>/dev/null)
  grep -q '<txt>' <<<"$out" || fail "$s.sh printed no <txt>"
done

echo "== secrets audit"
bash tools/audit.sh

echo "all tests passed"
