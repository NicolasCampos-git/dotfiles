set -Eeuo pipefail
umask 077
export LC_MESSAGES=C
die(){ echo "$*" >&2; exit 1; }
[[ $EUID != 0 && ${XDG_CURRENT_DESKTOP:-} == *XFCE* && ${XDG_SESSION_TYPE:-} == x11 ]] || die 'Ejecutá como usuario desde XFCE X11.'
xrandr --current >/dev/null || die 'Sin acceso a X11.'
xfconf-query -c xfce4-panel -p /panels >/dev/null || die 'Sin acceso al panel.'
P=xfce4-panel
state=${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-xfce
config=${XDG_CONFIG_HOME:-$HOME/.config}
panel=$config/xfce4/panel
helper=$config/xfce4/helpers.rc
lock(){
 mkdir -p "$state"
 exec 9>"$state/.lock"
 flock -n 9 || die 'Operación en curso.'
}
get(){ xfconf-query -c "$1" -p "$2"; }
array(){ get "$P" "$1" | awk '/^[[:space:]]*[0-9]+[[:space:]]*$/{s=s sep $1;sep=" "}END{print s}'; }
put(){
 local c=$1 p=$2 t=$3 v=$4 i
 local -a a=(-c "$c" -p "$p")
 if [[ $t == names ]]; then
   local -a names
   IFS=, read -ra names <<<"$v"
   for i in "${names[@]}"; do a+=(-t string -s "$i"); done
   xfconf-query -n -a "${a[@]}"
   return
 fi
 if [[ $t == array ]]; then
   a+=(-a)
   for i in $v; do a+=(-t int -s "$i"); done
 else
   a+=(-t "$t" -s "$v")
 fi
 xfconf-query -n "${a[@]}"
}
readval(){
 if [[ $3 == names ]]; then get "$1" "$2" | tail -n 4 | sed "s@^[[:space:]]*@@" | paste -sd,; return; fi
 if [[ $3 == array ]]; then array "$2"; else get "$1" "$2" 2>/dev/null || echo __absent__; fi
}
running(){ pgrep -u "$UID" -x xfce4-panel >/dev/null; }
stop(){
 if running; then xfce4-panel -q; fi
 for ((j=0;j<50;j++)); do if ! running; then return 0; fi; sleep .1; done
 return 1
}
start(){
 if ! running; then nohup xfce4-panel 9>&- >>"$b/panel.log" 2>&1 </dev/null & fi
 sleep 3
 running
}
setval(){
 local old
 old=$(readval "$1" "$2" "$3")
 [[ $old != "$4" ]] || return 0
 printf '%s|%s|%s|%s|%s\n' "$1" "$2" "$3" "${old//|/@PIPE@}" "${4//|/@PIPE@}" >>"$b/cambios"
 put "$@"
}
change(){ setval "$P" "$@"; }
terminal(){
 local tmp
 tmp=$(mktemp "$config/xfce4/.terminal.XXXXXXXX") || return 1
 if [[ -f $helper ]]; then sed '/^TerminalEmulator=/d' "$helper" >"$tmp" || return 1; fi
 if [[ -n $1 ]]; then printf '%s\n' "$1" >>"$tmp" || return 1; fi
 mv "$tmp" "$helper"
}
undo(){
 local c p t old new now failed=0
 stop || { start; return 1; }
 while IFS='|' read -r c p t old new; do
  old=${old//@PIPE@/|}; new=${new//@PIPE@/|}
  now=$(readval "$c" "$p" "$t")
  [[ $now != "$old" ]] || continue
  if [[ $now != "$new" ]]; then
   if [[ $p == /panels ]]; then
    for n in $now; do [[ " $new $old " == *" $n "* ]] || old+=" $n"; done
   else echo "Conservo cambio posterior en $p"; continue; fi
  fi
  if [[ $old == __absent__ ]]; then
   xfconf-query -c "$c" -p "$p" -r || failed=1
  else put "$c" "$p" "$t" "$old" || failed=1; fi
 done < <(tac "$b/cambios")
 if [[ -f $b/terminal ]] && grep -qsx 'TerminalEmulator=alacritty' "$helper"; then
  terminal "$(cat "$b/terminal")" || failed=1
 fi
 start || return 1
 ((failed==0)) || return 1
 mv "$state/activo" "$b/restaurado"
}
