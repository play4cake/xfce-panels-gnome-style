#!/bin/bash
# EN: Vitals-like: CPU %, RAM, GPU %, CPU/GPU temp, free space on /.
#   2026-11-05: CPU temp found by hwmon NAME (k10temp) - numbers shift when drivetemp loads;
#   fractional RAM/disk like fastfetch; numbers left-padded with U+2007 FIGURE SPACE (same
#   width as a digit in Ubuntu) so the panel width never changes and the centered clock stays put.
#   Tooltip language: Russian when the session locale is ru_*, English otherwise.
# RU: Как Vitals: CPU %, ОЗУ, GPU %, температура CPU/GPU, свободное место на /.
#   2026-11-05: температура CPU ищется по ИМЕНИ hwmon (k10temp), потому что номера сдвигаются, когда
#   загружается drivetemp; ОЗУ и диск дробные, как в fastfetch; числа дополнены слева знаком
#   U+2007 FIGURE SPACE (в Ubuntu он шириной с цифру), поэтому ширина панели не меняется и часы стоят на месте.
#   Язык подсказки: русский, если локаль сеанса ru_*, иначе английский.
case "${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}" in ru*) L=ru ;; *) L=en ;; esac
I() { printf "<span font_family='FontAwesome' foreground='#737aa2'>\u$1</span>"; }
FS=$(printf ' ')
# EN: pad with figure spaces
# RU: дополнить пробелами шириной с цифру
F() { local s; s=$(printf "%${1}s" "$2"); printf '%s' "${s// /$FS}"; }
S=${XDG_RUNTIME_DIR:-/tmp}/gpanel-cpu
read -r _ u n s id io irq sirq st _ < /proc/stat
t=$((u+n+s+id+io+irq+sirq+st)); b=$((id+io))
if [ -f "$S" ]; then read -r pt pb < "$S"; dt=$((t-pt)); db=$((b-pb)); cpu=$(( dt>0 ? (100*(dt-db))/dt : 0 )); else cpu=0; fi
echo "$t $b" > "$S"
read -r ram ramt rampct < <(awk '/MemTotal/{t=$2} /MemAvailable/{a=$2} END{printf "%.2f %.2f %.0f", (t-a)/1048576, t/1048576, 100*(t-a)/t}' /proc/meminfo)
ct=""; for h in /sys/class/hwmon/hwmon*; do [ "$(cat "$h/name" 2>/dev/null)" = k10temp ] && ct=$(awk '{printf "%d", $1/1000}' "$h/temp1_input") && break; done
g=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | tr -d ' ')
gu=${g%%,*}; r=${g#*,}; gt=${r%%,*}; r=${r#*,}; gmu=${r%%,*}; gmt=${r#*,}
read -r dsz dus dav < <(df -B1 --output=size,used,avail / | tail -1)
G() { awk -v b="$1" 'BEGIN{printf "%.2f", b/1073741824}'; }
dfree=$(G "$dav"); dused=$(G "$dus"); dtot=$(G "$dsz"); dpct=$(( 100*dus/dsz ))
echo "<txt> $(I f0e4)  $(F 3 "$cpu")%   $(I f2db)  $(F 5 "$ram")GB $(F 5 "($rampct%)")   $(I f26c)  $(F 3 "${gu:-?}")%   $(I f2c9)  $(F 2 "${ct:-?}")°  $(F 2 "${gt:-?}")°   $(I f0a0)  $(F 6 "$dfree")GB </txt>"
if [ "$L" = ru ]; then
  l_temp="Температура CPU (Tctl)"; l_gpu="GPU"; l_vram="видеопамять"; l_mb="МБ"; l_disk="Диск (/)"; l_free="свободно"
else
  l_temp="CPU temperature (Tctl)"; l_gpu="GPU"; l_vram="video memory"; l_mb="MB"; l_disk="Disk (/)"; l_free="free"
fi
echo "<tool>CPU: ${cpu}%  ·  $(awk -F: '/model name/{print $2; exit}' /proc/cpuinfo | sed 's/^ //')
${l_temp}: ${ct:-?}°C
RAM: ${ram} GiB / ${ramt} GiB (${rampct}%)
${l_gpu}: ${gu:-?}%  ·  ${gt:-?}°C  ·  ${l_vram} ${gmu:-?} / ${gmt:-?} ${l_mb}
${l_disk}: ${dused} GiB / ${dtot} GiB (${dpct}%), ${l_free} ${dfree} GiB</tool>"
echo "<txtclick>xfce4-taskmanager</txtclick>"
