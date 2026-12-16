#!/bin/bash
# Temperature + condition from the xfce4-weather-plugin cache (logic lives in weather.py, 2026-11-05).
exec python3 -I "$(dirname "$(readlink -f "$0")")/weather.py"
