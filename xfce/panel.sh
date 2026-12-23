# Reservar identificadores sin reutilizar paneles ni archivos anteriores.
used=$(xfconf-query -c "$P" -l)
next=100
allocate(){
 while [[ $used == *"/panel-$next"* || $used == *"/plugin-$next"* ]] || compgen -G "$panel/*-$next*" >/dev/null; do ((++next)); done
 printf -v "$1" %d "$next"
 ((++next))
}
allocate top
allocate bottom
upper=()
lower=()
row=upper
plugin(){
 allocate id
 if [[ $row == upper ]]; then upper+=("$id"); else lower+=("$id"); fi
 key=/plugins/plugin-$id
 put "$P" "$key" string "$1"
}
prop(){ put "$P" "$key/$1" "$2" "$3"; }
gap(){ plugin separator; prop style uint 0; prop expand bool "${1:-false}"; }
key=/panels/panel-$top
prop position string 'p=6;x=0;y=0'
prop position-locked bool true
prop length uint 100
prop size uint 28
prop icon-size uint 0
gap; gap
plugin applicationsmenu
prop button-title string ''
prop button-icon string debian-swirl
gap
plugin genmon
printf 'Command="%s/aplicacion.sh"\nUseLabel=0\nUpdatePeriod=1000\n' "$PWD/xfce" > "$panel/genmon-$id.rc"
gap
plugin pager
prop miniature-view bool true
prop rows uint 1
prop numbering bool false
gap true
plugin clock
clock=$id
prop mode uint 2
prop digital-layout uint 3
prop digital-time-format string '%d/%m · %H:%M'
gap true
plugin systray
prop square-icons bool true
gap
plugin pulseaudio
prop enable-keyboard-shortcuts bool true
if grep -qsx Battery /sys/class/power_supply/*/type; then
 gap
 plugin power-manager-plugin
 prop show-panel-label int 1
fi
gap
plugin notification-plugin
gap
plugin actions
prop custom-title string '⏻'
prop button-title uint 3
prop appearance uint 1
gap; gap
put "$P" /panels/panel-$top/plugin-ids array "${upper[*]}"
