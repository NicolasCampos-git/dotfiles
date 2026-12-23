#!/bin/bash
set -e
cd "$(dirname "$(realpath "$0")")"
source lib/funciones.sh
xrandr --current | grep ' connected'
running || die 'Panel detenido.'
get xsettings /Net/ThemeName
get xsettings /Net/IconThemeName
get xfwm4 /general/workspace_count
xfce4-mime-helper -q TerminalEmulator
echo "Paneles $(array /panels)"
if [[ -f $state/activo ]]; then
 b=$(cat "$state/activo")
 [[ $(array /panels) == "$(cat "$b/paneles")" ]] || die 'Cambió la lista de paneles.'
 [[ $(get xsettings /Net/IconThemeName) == Papirus-Dark && $(xfce4-mime-helper -q TerminalEmulator) == alacritty ]] || die 'Revisá iconos y terminal.'
fi
