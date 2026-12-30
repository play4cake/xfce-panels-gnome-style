#!/bin/bash
# EN: SpeedBuzz-like network speed (all interfaces except lo and bridges/veth of containers and VMs).
#   2026-11-05: fixed-width output (Ubuntu Mono, number padded to 5, unit to 4) so the
#   centered clock/weather don't shift when the speed grows from 2 to 3+ digits.
#   Tooltip language: Russian when the session locale is ru_*, English otherwise.
# RU: Скорость сети, как в SpeedBuzz (все интерфейсы, кроме lo и мостов/veth контейнеров и ВМ).
#   2026-11-05: вывод постоянной ширины (Ubuntu Mono, число дополнено до 5 знаков, единица до 4), чтобы
#   часы и погода по центру не сдвигались, когда скорость вырастает с 2 до 3 и более цифр.
#   Язык подсказки: русский, если локаль сеанса ru_*, иначе английский.
case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ru*) L=ru ;; *) L=en ;; esac
S=${XDG_RUNTIME_DIR:-/tmp}/gpanel-net
read -r rx tx < <(awk -F'[: ]+' 'NR>2 && $2!~/^(lo|docker|veth|br-|virbr)/{r+=$3; t+=$11} END{print r+0, t+0}' /proc/net/dev)
now=$(date +%s%N)
if [ -f "$S" ]; then read -r prx ptx pn < "$S"; dt=$(( (now-pn)/1000000 )); [ "$dt" -le 0 ] && dt=1; dr=$(( (rx-prx)*1000/dt )); du=$(( (tx-ptx)*1000/dt )); else dr=0; du=0; fi
[ "$dr" -lt 0 ] && dr=0; [ "$du" -lt 0 ] && du=0
echo "$rx $tx $now" > "$S"
# EN: h: human speed; h fixed -> padded for the panel
# RU: h: скорость в удобном виде; h fixed -> с дополнением пробелами для панели
h() { awk -v b=$1 -v f=$2 'BEGIN{
  if (b<1024) { n=sprintf("%d", b); u="B/s" }
  else if (b<1048576) { n=sprintf("%.0f", b/1024); u="KB/s" }
  else { n=sprintf("%.1f", b/1048576); u="MB/s" }
  if (f) printf "%5s %-4s", n, u; else printf "%s %s", n, u }'; }
echo "<txt> <span foreground='#7aa2f7'>↓</span><span font_family='Ubuntu Mono' weight='bold' size='12pt'>$(h $dr 1)</span>  <span foreground='#ff9e64'>↑</span><span font_family='Ubuntu Mono' weight='bold' size='12pt'>$(h $du 1)</span> </txt>"
ip=$(ip -4 -o addr show scope global | awk '{print $2": "$4}' | head -3)
[ "$L" = ru ] && title="Скорость сети" || title="Network speed"
echo "<tool>$title: ↓ $(h $dr)  ↑ $(h $du)
${ip}</tool>"
