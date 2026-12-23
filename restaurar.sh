#!/bin/bash
set -e
cd "$(dirname "$(realpath "$0")")"
source lib/funciones.sh
lock
[[ -f $state/activo ]] || { echo 'Sin perfil activo.'; exit 0; }
b=$(cat "$state/activo")
[[ -f $b/cambios ]] || die 'Falta el registro de cambios.'
undo
echo 'Perfil anterior restaurado.'
