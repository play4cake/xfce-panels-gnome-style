#!/bin/bash
# EN: GNOME-style workspace pill: current = long bar, others = dots. Click: app search.
# RU: Индикатор рабочих столов, как в GNOME: текущий = длинная полоска, остальные = точки. Клик: поиск приложений.
case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ru*) L=ru ;; *) L=en ;; esac
n=$(xdotool get_num_desktops 2>/dev/null || echo 1); c=$(xdotool get_desktop 2>/dev/null || echo 0)
o=""
for ((i=0;i<n;i++)); do
  if [ "$i" -eq "$c" ]; then o+="<span foreground='#ff9e64' font_weight='heavy'>━━━</span>  "; else o+="<span foreground='#565f89'>●</span>  "; fi
done
echo "<txt>  ${o%  }  </txt><txtclick>$(dirname "$(readlink -f "$0")")/apps.sh</txtclick>"
if [ "$L" = ru ]; then echo "<tool>Рабочий стол $((c+1)) из $n · клик — все приложения</tool>"
else echo "<tool>Workspace $((c+1)) of $n · click: all applications</tool>"; fi
