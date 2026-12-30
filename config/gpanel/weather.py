#!/usr/bin/env python3
# EN: 2026-11-05: temperature + short condition text from the xfce4-weather-plugin cache.
#   The condition is padded to a fixed PIXEL width (measured with Pango in the panel font),
#   so the centered clock never moves when "Fog" turns into "Partly cloudy".
# RU: 2026-11-05: температура и короткое описание погоды из кэша xfce4-weather-plugin.
#   Описание дополняется до постоянной ширины в ПИКСЕЛЯХ (измеряется через Pango шрифтом панели),
#   чтобы часы по центру не двигались, когда «Fog» меняется на «Partly cloudy».
import glob, os, datetime, subprocess

FONT = "Ubuntu Medium 11"      # font of the condition text (span below) · шрифт описания погоды (span ниже)
WIDTH = 100                    # px; longest label "Thunderstorm" = 99 px · px; самая длинная подпись "Thunderstorm" = 99 px
COLOR = "#a9b1d6"              # Tokyo Night fg_dark · fg_dark из Tokyo Night

files = sorted(glob.glob(os.path.expanduser("~/.cache/xfce4/weather/weatherdata_*")), key=os.path.getmtime)
if not files:
    print("<txt></txt>")
    raise SystemExit

now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
slices, cur = [], None
with open(files[-1], encoding="utf-8") as f:
    for line in f:
        line = line.strip()
        if line.startswith("[timeslice"):
            cur = {}
            slices.append(cur)
        elif cur is not None and "=" in line:
            k, v = line.split("=", 1)
            cur[k] = v

# EN: temperature/humidity/wind: latest point slice not in the future (else the first one)
# RU: температура/влажность/ветер: последняя точка не из будущего (если такой нет, первая)
points = [s for s in slices if s.get("start") == s.get("end") and "temperature_value" in s]
past = [s for s in points if s["start"] <= now]
pt = past[-1] if past else (points[0] if points else {})
# EN: condition: the shortest interval slice that covers "now"
# RU: погода: самый короткий интервал, в который попадает «сейчас»
iv = [s for s in slices if s.get("start", "") <= now < s.get("end", "") and "symbol" in s]
iv.sort(key=lambda s: s["end"])
sym = iv[0]["symbol"] if iv else ""


def label(s):
    if not s:
        return ""
    if "THUNDER" in s:
        return "Thunderstorm"
    if s == "FOG":
        return "Fog"
    if "SNOW" in s:
        return "Heavy snow" if "HEAVY" in s else "Light snow" if "LIGHT" in s else "Snow showers" if s.endswith("SUN") else "Snow"
    if "SLEET" in s:
        return "Sleet"
    if "DRIZZLE" in s:
        return "Drizzle"
    if "RAIN" in s:
        return "Heavy rain" if "HEAVY" in s else "Light rain" if "LIGHT" in s else "Rain showers" if s.endswith("SUN") else "Rain"
    return {"SUN": "Clear", "LIGHTCLOUD": "Mostly clear", "PARTLYCLOUD": "Partly cloudy", "CLOUD": "Cloudy"}.get(s, s.capitalize())


desc = label(sym)


def pad(text):
    try:
        import gi
        gi.require_version("Pango", "1.0")
        gi.require_version("PangoCairo", "1.0")
        from gi.repository import Pango, PangoCairo
        lay = Pango.Layout.new(PangoCairo.FontMap.get_default().create_context())
        lay.set_font_description(Pango.FontDescription.from_string(FONT))
        out = text
        # EN: normal spaces, then hair spaces to fine-tune
        # RU: обычные пробелы, затем волосяные для точной подгонки
        for filler in (" ", " "):
            while True:
                lay.set_text(out + filler, -1)
                if lay.get_pixel_size()[0] > WIDTH:
                    break
                out += filler
        return out
    except Exception:
        return text.ljust(int(WIDTH / 6))


t = pt.get("temperature_value")
temp = "%+.0f" % float(t) if t else "?"
print("<txt> %s°  <span font_desc='%s' foreground='%s'>%s</span></txt>" % (temp, FONT, COLOR, pad(desc)))
RU = (os.environ.get("LC_ALL") or os.environ.get("LC_MESSAGES") or os.environ.get("LANG") or "").startswith("ru")
# EN: place name = the first part of the weather plugin's location name (set in the plugin settings)
# RU: название места = первая часть названия места в плагине погоды (задаётся в настройках плагина)
try:
    place = subprocess.run(["xfconf-query", "-c", "xfce4-panel", "-p", "/plugins/plugin-9/location/name"],
                           capture_output=True, text=True, timeout=3).stdout.split(",")[0].strip()
except Exception:
    place = ""
tip = ["%s: %s°C" % (place or ("Погода" if RU else "Weather"), temp)]
if desc:
    tip.append(desc)
if pt.get("humidity_value"):
    tip.append(("влажность %.0f%%" if RU else "humidity %.0f%%") % float(pt["humidity_value"]))
if pt.get("wind_speed_mps"):
    tip.append(("ветер %.0f м/с %s" if RU else "wind %.0f m/s %s") % (float(pt["wind_speed_mps"]), pt.get("wind_dir_name", "")))
print("<tool>%s</tool>" % ", ".join(tip).strip())
