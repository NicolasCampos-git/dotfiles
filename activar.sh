#!/bin/bash
set -e
cd "$(dirname "$(realpath "$0")")"
source lib/funciones.sh
lock
if [[ -f $state/activo ]]; then echo 'Ya hay un perfil registrado. Usá verificar.sh o restaurar.sh.'; exit 0; fi
running || die 'Iniciá el panel de XFCE.'
xprop -id "$(xprop -root _NET_SUPPORTING_WM_CHECK | awk '{print $NF}')" _NET_WM_NAME | grep -qi xfwm4 || die 'Se requiere Xfwm4.'
(cd recursos && sha256sum -c SHA256SUMS)
for p in docklike genmon pulseaudio notification-plugin power-manager-plugin; do
 [[ -s /usr/share/xfce4/panel/plugins/$p.desktop ]] || die "Falta $p. Ejecutá instalar.sh."
done
[[ -s /usr/share/icons/Papirus-Dark/index.theme || -s ${XDG_DATA_HOME:-$HOME/.local/share}/icons/Papirus-Dark/index.theme ]] || die 'Falta Papirus-Dark.'
command -v alacritty >/dev/null
[[ ! -L $helper && -n $(array /panels) ]] || die 'Revisá helpers.rc y los paneles.'
b=$(mktemp -d "$state/$(date +%Y%m%d-%H%M%S)-XXXXXXXX")
echo "Respaldo en $b"
for dir in xfce4 gtk-3.0 gtk-4.0; do
 if [[ -d $config/$dir ]]; then cp -a "$config/$dir" "$b/"; fi
done
for c in xfce4-panel xfwm4 xsettings; do xfconf-query -c "$c" -lv >"$b/$c.txt"; done
mkdir -p "$panel"
touch "$b/cambios"
echo "$b" > "$state/activo"
trap 'trap - EXIT; echo "Recuperando perfil"; undo || echo "Reintentá con restaurar.sh"; exit 1' EXIT
stop
source xfce/panel.sh
source xfce/dock.sh
source xfce/apariencia.sh
echo "$top $bottom" > "$b/paneles"
change /panels array "$top $bottom"
start
[[ $(array /panels) == "$top $bottom" && $(array /panels/panel-$top/plugin-ids) == "${upper[*]}" && $(array /panels/panel-$bottom/plugin-ids) == "${lower[*]}" ]]
trap - EXIT
echo 'Perfil activado.'
