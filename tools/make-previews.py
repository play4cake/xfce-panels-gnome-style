#!/usr/bin/env python3
"""EN: Draws the preview images (docs/*.svg) from the real palette and layout of the configs.
  Run: python3 -I tools/make-previews.py && tools/render-images.sh   (needs Chrome/Chromium)
RU: Рисует картинки для просмотра (docs/*.svg) по настоящей палитре и раскладке из настроек.
  Запуск: python3 -I tools/make-previews.py && tools/render-images.sh   (нужен Chrome/Chromium)
"""
import os

BG, WIN, SURF, SURF2 = "#0a1428", "#1a1b26", "#24283b", "#292e42"
FG, DIM, ICON, ACC, WARM, COOL = "#c0caf5", "#565f89", "#737aa2", "#ff9e64", "#e0af68", "#7aa2f7"
GREEN, RED, PURPLE, CYAN, FGD = "#9ece6a", "#f7768e", "#bb9af7", "#7dcfff", "#a9b1d6"
FONT = "Ubuntu, 'Ubuntu Sans', 'DejaVu Sans', sans-serif"
MONO = "'Ubuntu Mono', 'DejaVu Sans Mono', monospace"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs")


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def t(x, y, s, size=11, fill=FG, weight=500, anchor="start", family=FONT, extra=""):
    return f'<text x="{x:.1f}" y="{y:.1f}" font-family="{family}" font-size="{size}" font-weight="{weight}" fill="{fill}" text-anchor="{anchor}" {extra}>{esc(s)}</text>'


def icon(kind, x, cy, s=1.0, fill=ICON):
    """EN: Tiny vector stand-ins for the FontAwesome glyphs of the vitals (x = left edge).
    RU: Маленькие векторные замены значков FontAwesome из показателей (x = левый край).
    """
    r = 6 * s
    if kind == "cpu":
        return (f'<rect x="{x+2*s:.1f}" y="{cy-4*s:.1f}" width="{8*s:.1f}" height="{8*s:.1f}" rx="1" fill="none" stroke="{fill}" stroke-width="{1.4*s:.1f}"/>'
                f'<path d="M{x+4*s:.1f} {cy-6*s:.1f}v2M{x+8*s:.1f} {cy-6*s:.1f}v2M{x+4*s:.1f} {cy+4*s:.1f}v2M{x+8*s:.1f} {cy+4*s:.1f}v2" stroke="{fill}" stroke-width="{1.2*s:.1f}"/>')
    if kind == "ram":
        return (f'<rect x="{x:.1f}" y="{cy-3.5*s:.1f}" width="{12*s:.1f}" height="{7*s:.1f}" rx="1" fill="none" stroke="{fill}" stroke-width="{1.4*s:.1f}"/>'
                f'<path d="M{x+3*s:.1f} {cy+3.5*s:.1f}v2M{x+6*s:.1f} {cy+3.5*s:.1f}v2M{x+9*s:.1f} {cy+3.5*s:.1f}v2" stroke="{fill}" stroke-width="{1.2*s:.1f}"/>')
    if kind == "gpu":
        return (f'<rect x="{x:.1f}" y="{cy-4*s:.1f}" width="{12*s:.1f}" height="{8*s:.1f}" rx="1.5" fill="none" stroke="{fill}" stroke-width="{1.4*s:.1f}"/>'
                f'<circle cx="{x+6*s:.1f}" cy="{cy:.1f}" r="{2.2*s:.1f}" fill="none" stroke="{fill}" stroke-width="{1.2*s:.1f}"/>')
    if kind == "temp":
        return (f'<rect x="{x+4.5*s:.1f}" y="{cy-6*s:.1f}" width="{3*s:.1f}" height="{9*s:.1f}" rx="1.5" fill="none" stroke="{fill}" stroke-width="{1.3*s:.1f}"/>'
                f'<circle cx="{x+6*s:.1f}" cy="{cy+4*s:.1f}" r="{2.6*s:.1f}" fill="{fill}"/>')
    if kind == "disk":
        return (f'<rect x="{x:.1f}" y="{cy-4*s:.1f}" width="{12*s:.1f}" height="{8*s:.1f}" rx="1.5" fill="none" stroke="{fill}" stroke-width="{1.4*s:.1f}"/>'
                f'<circle cx="{x+9*s:.1f}" cy="{cy+1*s:.1f}" r="{1*s:.1f}" fill="{fill}"/>')
    if kind == "clock":
        return (f'<circle cx="{x+6*s:.1f}" cy="{cy:.1f}" r="{5.5*s:.1f}" fill="none" stroke="{fill}" stroke-width="{1.4*s:.1f}"/>'
                f'<path d="M{x+6*s:.1f} {cy-3*s:.1f}V{cy:.1f}l{2.5*s:.1f} {1.5*s:.1f}" fill="none" stroke="{fill}" stroke-width="{1.3*s:.1f}"/>')
    if kind == "grid":
        d = ""
        for i in range(3):
            for j in range(3):
                d += f'<rect x="{x+i*5*s:.1f}" y="{cy-7*s+j*5*s:.1f}" width="{3.4*s:.1f}" height="{3.4*s:.1f}" rx="0.6" fill="{fill}"/>'
        return d
    if kind == "sun":
        return (f'<circle cx="{x+7*s:.1f}" cy="{cy:.1f}" r="{3.4*s:.1f}" fill="{WARM}"/>'
                f'<path d="M{x+7*s:.1f} {cy-7*s:.1f}v2M{x+7*s:.1f} {cy+5*s:.1f}v2M{x:.1f} {cy:.1f}h2M{x+12*s:.1f} {cy:.1f}h2" stroke="{WARM}" stroke-width="{1.3*s:.1f}"/>')
    if kind == "vol":
        return (f'<path d="M{x:.1f} {cy-2*s:.1f}h{3*s:.1f}l{4*s:.1f} {-3*s:.1f}v{10*s:.1f}l{-4*s:.1f} {-3*s:.1f}h{-3*s:.1f}z" fill="{fill}"/>'
                f'<path d="M{x+9*s:.1f} {cy-3*s:.1f}q{3*s:.1f} {3*s:.1f} 0 {6*s:.1f}" fill="none" stroke="{fill}" stroke-width="{1.3*s:.1f}"/>')
    if kind == "bell":
        return (f'<path d="M{x+1*s:.1f} {cy+3*s:.1f}h{10*s:.1f}l{-1.5*s:.1f} {-2*s:.1f}v{-3*s:.1f}a{3.5*s:.1f} {3.5*s:.1f} 0 0 0 {-7*s:.1f} 0v{3*s:.1f}z" fill="{fill}"/>'
                f'<circle cx="{x+6*s:.1f}" cy="{cy+5*s:.1f}" r="{1.3*s:.1f}" fill="{fill}"/>')
    if kind == "power":
        return (f'<path d="M{x+3*s:.1f} {cy-4*s:.1f}a{5*s:.1f} {5*s:.1f} 0 1 0 {6*s:.1f} 0" fill="none" stroke="{fill}" stroke-width="{1.5*s:.1f}" stroke-linecap="round"/>'
                f'<path d="M{x+6*s:.1f} {cy-7*s:.1f}v{6*s:.1f}" stroke="{fill}" stroke-width="{1.5*s:.1f}" stroke-linecap="round"/>')
    return ""


def panel(x0, y0, width_units, view_from, scale, hh=36):
    """EN: The real 2560 px panel, cut to the range [view_from, view_from+width_units) and drawn at `scale`.
    RU: Настоящая панель 2560 px, вырезанная по диапазону [view_from, view_from+width_units), в масштабе `scale`.
    """
    g = f'<g transform="translate({x0},{y0}) scale({scale})"><clipPath id="c{view_from}"><rect x="{view_from}" width="{width_units}" height="{hh}"/></clipPath><g clip-path="url(#c{view_from})" transform="translate({-view_from},0)">'
    g += f'<rect x="0" y="0" width="2560" height="{hh}" fill="{BG}" fill-opacity="0.92"/>'
    cy = hh / 2
    # EN: workspaces pill: current = long orange bar, others = dots
    # RU: индикатор рабочих столов: текущий = длинная оранжевая полоска, остальные = точки
    g += f'<rect x="56" y="{cy-2}" width="26" height="4" rx="2" fill="{ACC}"/>'
    for i in range(3):
        g += f'<circle cx="{98+i*16}" cy="{cy}" r="3.6" fill="{DIM}"/>'
    # vitals · показатели
    x = 178
    items = [("cpu", "6%", 34), ("ram", "1.84GB (6%)", 96), ("gpu", "0%", 34), ("temp", "43°  30°", 62), ("disk", "85.45GB", 70)]
    for kind, txt, w in items:
        g += icon(kind, x, cy)
        g += t(x + 20, cy + 4.5, txt, 12.5, FG, 500)
        x += 20 + w + 34
    # centre block · блок по центру
    g += icon("grid", 1118, cy, 0.9, FGD)
    g += t(1166, cy + 4.5, "Thu 5 Nov   07:38:27", 13, FG, 700)
    g += icon("sun", 1322, cy, 0.9)
    g += t(1346, cy + 4.5, "+2°", 13, FG, 700) + t(1382, cy + 4.5, "Sleet", 12.5, FGD, 500)
    # network speed · скорость сети
    g += t(1650, cy + 5, "↓", 13, COOL, 700, family=MONO) + t(1664, cy + 5, "155 B/s", 14.5, FG, 700, family=MONO)
    g += t(1760, cy + 5, "↑", 13, ACC, 700, family=MONO) + t(1774, cy + 5, "65 B/s", 14.5, FG, 700, family=MONO)
    g += icon("clock", 1900, cy, 0.9) + t(1922, cy + 4.5, "9m", 12.5, FG, 500)
    # tray · область уведомлений
    g += f'<circle cx="2010" cy="{cy}" r="6" fill="none" stroke="{ICON}" stroke-width="1.4"/><circle cx="2042" cy="{cy}" r="6" fill="{ICON}" fill-opacity=".5"/><rect x="2066" y="{cy-6}" width="12" height="12" rx="3" fill="none" stroke="{ICON}" stroke-width="1.4"/>'
    g += t(2108, cy + 4.5, "EN", 12.5, FG, 500) + icon("vol", 2142, cy, 1, FGD) + icon("bell", 2178, cy, 1, FGD) + icon("power", 2214, cy, 1, FGD)
    g += "</g></g>"
    return g


def dock(x0, y0, w, n, icon=32, colors=None, label=None, scale=1.0):
    h = icon + 16
    g = f'<rect x="{x0}" y="{y0}" width="{w}" height="{h*scale:.0f}" fill="{BG}" fill-opacity="0.9"/>'
    colors = colors or [ACC, COOL, GREEN, PURPLE, WARM, CYAN, RED]
    step = icon * 1.3 * scale
    total = n * step
    sx = x0 + (w - total) / 2 + (step - icon * scale) / 2
    for i in range(n):
        c = colors[i % len(colors)]
        g += f'<rect x="{sx+i*step:.1f}" y="{y0+8*scale:.1f}" width="{icon*scale:.1f}" height="{icon*scale:.1f}" rx="{7*scale:.1f}" fill="{c}" fill-opacity=".85"/>'
    return g


def svg(w, h, body, defs=""):
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{defs}</defs>{body}</svg>\n'


def wallpaper(w, h, grid=48):
    d = f'<linearGradient id="wall" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#0a1428"/><stop offset="1" stop-color="#14203d"/></linearGradient>'
    b = f'<rect width="{w}" height="{h}" fill="url(#wall)"/>'
    dots = "".join(f'<circle cx="{x}" cy="{y}" r="1.3"/>' for x in range(grid // 2, w, grid) for y in range(grid // 2, h, grid))
    b += f'<g fill="#bd7048" opacity="0.28">{dots}</g>'
    b += f'<ellipse cx="{w*0.82:.0f}" cy="{h*0.95:.0f}" rx="{w*0.35:.0f}" ry="{h*0.5:.0f}" fill="#bd7048" opacity="0.10"/>'
    return d, b


def write(name, s):
    with open(os.path.join(OUT, name), "w", encoding="utf-8") as f:
        f.write(s)


# --- banner 1280x320 · баннер 1280x320 ---
W, H = 1280, 320
d, b = wallpaper(W, H)
b += panel(0, 0, 2560, 0, 0.5, 36)
b += t(640, 120, "xfce-panels-gnome-style", 54, FG, 700, "middle")
b += t(640, 164, "A GNOME-like top panel, dock and Tokyo Night colours for Xfce", 21, FGD, 500, "middle")
b += f'<rect x="590" y="186" width="100" height="4" rx="2" fill="{ACC}"/>'
b += t(640, 226, "Конфиги панели Xfce в стиле GNOME · EN / RU", 17, DIM, 500, "middle")
b += dock(0, 262, W, 9, 28)
write("banner.svg", svg(W, H, b, d))

# --- panel preview 1800 x 520 · картинка панели 1800 x 520 ---
W, H = 1800, 590
d, b = wallpaper(W, H, 60)
b += t(40, 46, "The top panel, left part and right part at 1.2×", 22, FG, 700)
b += t(40, 72, "Real layout of config/panel, 2560 px wide screen. Every grey item is a genmon script from config/gpanel.", 14, DIM, 500)
sc = 1.2
for row, (vf, vw, yy, caps) in enumerate([
    (0, 1110, 110, [(56, "workspaces", "ws.sh"), (178, "CPU · RAM · GPU · temperatures · free disk", "vitals.sh")]),
    (1105, 1455, 300, [(1118, "app grid · clock with seconds", "Whisker menu + clock"), (1322, "weather", "weather.sh"), (1650, "network speed", "net.sh"), (1900, "uptime", "uptime.sh"), (2108, "layout · volume · alerts · power", "tray + actions")]),
]):
    b += panel(40, yy, vw, vf, sc, 36)
    for ux, cap, sub in caps:
        px = 40 + (ux - vf) * sc
        if px < 20 or px > W - 80:
            continue
        b += f'<path d="M{px:.0f} {yy+36*sc+6:.0f}v22" stroke="{ACC}" stroke-width="1.5"/><circle cx="{px:.0f}" cy="{yy+36*sc+30:.0f}" r="3" fill="{ACC}"/>'
        b += t(px + 10, yy + 36 * sc + 34, cap, 15, FG, 700) + t(px + 10, yy + 36 * sc + 54, sub, 12.5, DIM, 500, family=MONO)
# EN: the dock below the two halves of the panel
# RU: док под двумя половинами панели
b += dock(0, 478, W, 8, 30)
b += t(W / 2, 560, "Plank dock, full width, transparent", 13, DIM, 500, "middle")
write("preview-panel.svg", svg(W, H, b, d))

# --- monitoring 1500 x 640 · показатели 1500 x 640 ---
W, H = 1500, 580
d, b = wallpaper(W, H, 60)
b += t(40, 46, "Monitoring on the panel", 24, FG, 700)
b += t(40, 72, "Nothing runs in the background: the panel calls each script on a timer: live values every 1–2 s, the rest every 1–5 min. Hover an item for the details.", 14, DIM, 500)


def card(x, y, w, title, sub, strip, lines, ch=250):
    out = f'<rect x="{x}" y="{y}" width="{w}" height="{ch}" rx="10" fill="{WIN}" stroke="{SURF2}"/>'
    out += t(x + 20, y + 34, title, 17, FG, 700) + t(x + 20, y + 54, sub, 12.5, DIM, 500, family=MONO)
    out += f'<rect x="{x+16}" y="{y+68}" width="{w-32}" height="34" rx="4" fill="{BG}"/>{strip}'
    out += f'<rect x="{x+16}" y="{y+112}" width="{w-32}" height="{16+len(lines)*21}" rx="6" fill="{SURF2}"/>'
    for i, ln in enumerate(lines):
        out += t(x + 30, y + 136 + i * 21, ln, 13, FGD, 500, family=MONO)
    return out


def strip_vitals(x, y):
    s = ""
    xx = x + 24
    for kind, txt, w in [("cpu", "6%", 22), ("ram", "1.84GB (6%)", 80), ("gpu", "0%", 22), ("temp", "43° 30°", 48), ("disk", "85.45GB", 56)]:
        s += icon(kind, xx, y + 17, 0.95) + t(xx + 18, y + 22, txt, 12, FG, 500)
        xx += 18 + w + 26
    return s


b += card(40, 100, 700, "vitals.sh", "CPU, RAM, GPU, temperatures, disk — click opens the task manager", strip_vitals(40, 168),
          ["CPU: 6%  ·  AMD Ryzen 5 2600 Six-Core Processor", "CPU temperature (Tctl): 43°C", "RAM: 1.84 GiB / 31.28 GiB (6%)",
           "GPU: 0%  ·  30°C  ·  video memory 312 / 6144 MB", "Disk (/): 61.3 GiB / 146.8 GiB (42%), free 85.45 GiB"])
b += card(760, 100, 340, "net.sh", "speed of all real interfaces",
          t(780 + 60, 168 + 22, "↓", 14, COOL, 700, family=MONO) + t(780 + 76, 168 + 22, "155 B/s", 15, FG, 700, family=MONO) + t(780 + 180, 168 + 22, "↑", 14, ACC, 700, family=MONO) + t(780 + 196, 168 + 22, "65 B/s", 15, FG, 700, family=MONO),
          ["Network speed: ↓ 155 B/s  ↑ 65 B/s", "enp3s0: 192.0.2.10/24"])
b += card(1120, 100, 340, "uptime.sh", "time since boot",
          icon("clock", 1140 + 90, 168 + 17, 0.95) + t(1140 + 110, 168 + 22, "9h 12m", 13, FG, 500),
          ["Up since: 2026-11-05 22:30:41"])
b += card(40, 380, 700, "weather.sh", "temperature + condition from the weather plugin's cache; the clock never moves",
          icon("sun", 40 + 250, 468, 0.95) + t(40 + 276, 473, "+2°", 13, FG, 700) + t(40 + 312, 473, "Sleet", 12.5, FGD, 500),
          ["Berlin: +2°C, Sleet, humidity 93%, wind 3 m/s SW"], 170)
b += card(760, 380, 700, "ws.sh", "GNOME-style workspace pill — click opens the centred app grid",
          f'<rect x="{760+300}" y="{468-2}" width="26" height="4" rx="2" fill="{ACC}"/>' + "".join(f'<circle cx="{760+342+i*16}" cy="{468}" r="3.6" fill="{DIM}"/>' for i in range(3)),
          ["Workspace 1 of 4 · click: all applications"], 170)
write("preview-monitoring.svg", svg(W, H, b, d))

# --- presets 1500 x 700 · наборы 1500 x 700 ---
W, H = 1500, 700
d, b = wallpaper(W, H, 60)
b += t(40, 46, "Presets", 24, FG, 700)
b += t(40, 72, "Dock launchers: ./apply.sh apply --dock minimal | author | <your folder>.  Colours: one Tokyo Night palette with an orange accent.", 14, DIM, 500)
b += t(40, 118, "dock-minimal", 17, FG, 700) + t(170, 118, "5 launchers: files, browser, terminal, task manager, all apps", 13, DIM, 500, family=MONO)
b += dock(40, 130, 1420, 5, 40)
b += t(40, 238, "dock-author", 17, FG, 700) + t(170, 238, "28 launchers of the author's desktop (needs those apps installed; missing ones are skipped)", 13, DIM, 500, family=MONO)
b += dock(40, 250, 1420, 28, 34)
b += t(40, 360, "Palette", 17, FG, 700)
sw = [("#0a1428", "panel / dock"), ("#1a1b26", "windows"), ("#24283b", "surfaces"), ("#c0caf5", "text"), ("#565f89", "dim"), ("#737aa2", "icons"), (ACC, "accent"), (WARM, "hover"), (COOL, "links, ↓")]
for i, (c, n) in enumerate(sw):
    x = 40 + i * 118
    b += f'<rect x="{x}" y="376" width="104" height="54" rx="8" fill="{c}" stroke="{SURF2}"/>' + t(x, 450, c, 12.5, FGD, 500, family=MONO) + t(x, 467, n, 12, DIM, 500)
# terminal · терминал
b += f'<rect x="40" y="490" width="640" height="180" rx="8" fill="{WIN}" stroke="{SURF2}"/><rect x="40" y="490" width="640" height="26" rx="8" fill="{SURF}"/>'
b += t(60, 508, "xfce4-terminal", 12, FGD, 500)
b += t(60, 542, "$ ./apply.sh check", 14, FG, 500, family=MONO)
b += t(60, 564, "    ok panel: layout active", 14, GREEN, 500, family=MONO) + t(60, 586, "    ok theme: Tokyonight-Orange-Dark installed", 14, GREEN, 500, family=MONO)
b += t(60, 608, "  warn dock: plank is not installed", 14, WARM, 500, family=MONO) + t(60, 636, "$ ", 14, FG, 500, family=MONO) + f'<rect x="78" y="624" width="9" height="16" fill="{ACC}"/>'
for i, c in enumerate(["#f7768e", "#9ece6a", "#e0af68", "#7aa2f7", "#bb9af7", "#7dcfff", "#a9b1d6", "#c0caf5"]):
    b += f'<rect x="{720+i*40}" y="494" width="34" height="34" rx="6" fill="{c}"/>'
b += t(720, 556, "terminal colours (config/terminal)", 13, DIM, 500)
b += f'<rect x="720" y="574" width="320" height="96" rx="8" fill="{WIN}" stroke="{SURF2}"/>' + t(738, 600, "VS Code", 13, FG, 700) + f'<rect x="738" y="614" width="120" height="30" rx="4" fill="{ACC}"/>' + t(798, 634, "Button", 13, WIN, 700, "middle") + f'<rect x="880" y="613" width="2" height="32" fill="{ACC}"/>' + t(895, 634, "cursor", 13, FGD, 500, family=MONO)
write("preview-presets.svg", svg(W, H, b, d))

# --- social preview 1280x640 · картинка для соцсетей 1280x640 ---
W, H = 1280, 640
d, b = wallpaper(W, H, 64)
b += panel(0, 0, 2560, 0, 0.5, 36)
b += t(640, 250, "xfce-panels-gnome-style", 70, FG, 700, "middle")
b += t(640, 306, "GNOME-like panel, dock and Tokyo Night for Xfce", 28, FGD, 500, "middle")
b += f'<rect x="570" y="334" width="140" height="5" rx="2.5" fill="{ACC}"/>'
b += t(640, 384, "configs · genmon monitoring · Plank dock · EN / RU", 20, DIM, 500, "middle")
b += dock(0, 560, W, 10, 40)
write("social-preview.svg", svg(W, H, b, d))
print("svg written")
