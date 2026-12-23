#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
[[ $EUID != 0 && ( ${1:-} == --simular || $# == 0 ) ]] || { echo 'Como usuario normal, usá bash instalar.sh [--simular]'; exit 1; }
(cd recursos && sha256sum -c SHA256SUMS)
mapfile -t paquetes < paquetes/debian.txt
faltan=()
for p in "${paquetes[@]}"; do
 if [[ $p == papirus-icon-theme && -s ${XDG_DATA_HOME:-$HOME/.local/share}/icons/Papirus-Dark/index.theme ]]; then continue; fi
 if [[ $(dpkg-query -W -f='${db:Status-Status}' "$p" 2>/dev/null || :) != installed ]]; then faltan+=("$p"); fi
done
if (( ${#faltan[@]} )); then
 args=(--no-remove --no-upgrade install "${faltan[@]}")
 sim=$(LC_ALL=C apt-get -s "${args[@]}")
 echo "$sim"
 if ! grep -Eq '^0 upgraded, [0-9]+ newly installed, 0 to remove' <<<"$sim" || grep -Eq '^(Remv |Inst (lightdm|sddm|xdm|gdm3|lxdm|light-locker)( |:))' <<<"$sim"; then echo 'Revisá los cambios de APT.'; exit 1; fi
 if [[ $# == 0 ]]; then sudo apt-get "${args[@]}"; fi
else echo 'Dependencias disponibles.'; fi
if (( $# )); then echo 'Simulación terminada.'; else echo 'En XFCE X11 ejecutá bash activar.sh'; fi
