#!/bin/bash
# EN: timeFromStart-like uptime.
#   Tooltip language: Russian when the session locale is ru_*, English otherwise.
# RU: Время работы, как в timeFromStart.
#   Язык подсказки: русский, если локаль сеанса ru_*, иначе английский.
case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ru*) L=ru ;; *) L=en ;; esac
s=$(cut -d. -f1 /proc/uptime); d=$((s/86400)); h=$(( (s%86400)/3600 )); m=$(( (s%3600)/60 ))
if [ "$L" = ru ]; then ud=д uh=ч um=м; else ud=d uh=h um=m; fi
if [ $d -gt 0 ]; then u="${d}${ud} ${h}${uh}"; elif [ $h -gt 0 ]; then u="${h}${uh} ${m}${um}"; else u="${m}${um}"; fi
echo "<txt> <span font_family='FontAwesome' foreground='#737aa2'>$(printf '')</span>  ${u} </txt>"
[ "$L" = ru ] && since="Включён" || since="Up since"
echo "<tool>$since: $(uptime -s)</tool>"
