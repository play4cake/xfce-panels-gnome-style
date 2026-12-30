#!/bin/bash
# EN: Opens the Whisker menu centred on the screen. Whisker has no "centre" option: the pointer is
#   put at the menu's future top-left corner, the menu is popped up there, and only after its window
#   is actually mapped it is pinned to the exact centre and the pointer goes back (no jumping).
# RU: Открывает меню Whisker по центру экрана. Своей настройки «по центру» у Whisker нет: указатель
#   ставится в будущий левый верхний угол меню, меню открывается там, и только когда его окно
#   появилось на экране, оно ставится точно в центр, а указатель возвращается (без скачков).
eval "$(xdotool getmouselocation --shell)"; ox=$X; oy=$Y
read -r sw sh < <(xdotool getdisplaygeometry)
mw=$(xfconf-query -c xfce4-panel -p /plugins/plugin-20/menu-width 2>/dev/null || echo 615)
mh=$(xfconf-query -c xfce4-panel -p /plugins/plugin-20/menu-height 2>/dev/null || echo 880)
x=$(( (sw - mw) / 2 )); y=$(( (sh - mh) / 2 )); [ "$y" -lt 40 ] && y=40
xdotool mousemove "$x" "$y"
xfce4-popup-whiskermenu --pointer
wid=$(timeout 2 xdotool search --sync --onlyvisible --name '^Whisker Menu$' 2>/dev/null | head -1)
[ -n "$wid" ] && xdotool windowmove "$wid" "$x" "$y"
xdotool mousemove "$ox" "$oy"
