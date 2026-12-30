# Changelog

## Unreleased

- README: pictures of the panel scripts, of how `apply.sh` works and of the terminal output, local badges. No code changes.
- README: the English and Russian parts match, explanations moved out of the code blocks.

## 1.0.1 — 2026-12-16

- Fixed a ShellCheck warning in `apply.sh` (`ensure_panel`). Nothing changes in how the script works.

## 1.0.0 — 2026-12-16

First public version. Built from the desktop config that has run on MX Linux 25.3 (Debian 13, Xfce 4.20) since 2026-11-05.

- `apply.sh` — `check` / `apply` / `restore`: copies the configs, sets xfconf and dconf values, remembers the previous state and puts it back on `restore`. Runs as the desktop user, downloads nothing.
- `install-deps.sh` — apt packages from `packages.txt` and the GTK theme built from a pinned commit; refuses to run outside Xfce without `--force`.
- Top panel: workspace pill, vitals, app grid + clock with seconds, weather, network speed, uptime, tray, power menu.
- Plank dock, full width and transparent; presets `minimal` and `author`.
- Tokyo Night colours with an orange accent for the terminal and VS Code.
- Tooltips in English or Russian by the session locale.
- Panel centre is taken from the screen width; weather location is a neutral default (Berlin), change it in the weather plugin.
- Tests with stub tools, secrets audit (`tools/audit.sh`), CI.
