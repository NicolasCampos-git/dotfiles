# Dotfiles

Las configuraciones están en `.config/`. Los scripts de la raíz gestionan [XFCE Tahoe](#xfce-tahoe) en GoldenDog 2 y Debian 13.

- [Sway y su barra](.config/sway/README.md) · [Fondos](wallpapers/)
- [Alacritty](.config/alacritty/alacritty.toml) · [Starship](.config/starship.toml) · [Fastfetch](.config/fastfetch/config.jsonc)

## Guía rápida

### [Neovim](.config/nvim/README.md)

En modo normal, pulsá `Espacio` y esperá para ver el menú. Tecleá las letras en orden.

| Acción | Atajo |
| --- | --- |
| Abrir el explorador / guardar | `Espacio e` / `Espacio s` |
| Buscar archivos / texto | `Espacio ff` / `Espacio fg` |
| Ver buffers / archivos recientes | `Espacio fb` / `Espacio fr` |
| Revisar cambios de Git | `Espacio gd` |
| Formatear / ver acciones de código | `Espacio cf` / `Espacio ca` |
| Renombrar símbolo / ir a definición | `Espacio cr` / `Espacio cd` |
| Ver diagnóstico actual / listar todos | `Espacio dd` / `Espacio dl` |
| Mostrar u ocultar la terminal de la pestaña | `Ctrl + /` |
| Ir a izquierda, abajo, arriba o derecha | `Ctrl + h/j/k/l` |

### [tmux](.config/tmux/README.md)

**P** significa `Ctrl + b`. Soltá las teclas y pulsá la siguiente. Los atajos con Alt se pulsan juntos, sin prefijo.

| Acción | Atajo |
| --- | --- |
| Dividir arriba y abajo / izquierda y derecha | `P h` / `P v` |
| Cambiar de panel / ajustar su tamaño | `Ctrl + Alt + flecha` / `Ctrl + Alt + Shift + flecha` |
| Crear ventana / sesión | `P c` / `P C` |
| Cambiar de ventana / sesión | `Alt + ←/→` / `Alt + ↑/↓` |
| Seleccionar, copiar y pegar | `P [`, luego `v`, mové el cursor, `y` y `P ]` |
| Desconectarte sin cerrar procesos / volver desde la terminal | `P d` / `tmux attach` |
| Recargar configuración / consultar atajos | `P q` / `P ?` |

## Restaurar configuraciones

Ejecutá los bloques en Bash desde la raíz de dotfiles. Elegí las aplicaciones en `apps`. Para restaurar solo tmux, usá `apps=(tmux)`. Podés sumar `alacritty` o `sway` a la lista.

Si vas a restaurar Neovim, guardá tu trabajo, cerralo y revisá las [dependencias](.config/nvim/README.md#plugins-y-dependencias). Si usás enlaces simbólicos en la configuración, comprobá sus destinos. Guardá los respaldos fuera de la carpeta sincronizada.

```bash
(
  set -e
  apps=(nvim tmux)
  config=${XDG_CONFIG_HOME:-$HOME/.config}
  state=${XDG_STATE_HOME:-$HOME/.local/state}
  mkdir -p "$state"
  backup=$(mktemp -d "$state/dotfiles-editor.XXXXXXXX")
  echo "Respaldo en $backup"
  for dir in "${apps[@]}"; do
    case "$dir" in
      nvim) files=(.config/nvim/{init.lua,README.md,nvim-pack-lock.json}) ;;
      tmux) files=(.config/tmux/tmux.conf) ;;
      alacritty) files=(.config/alacritty/alacritty.toml) ;;
      sway) files=(.config/sway/{config,status.py}) ;;
      *) exit 1 ;;
    esac
    if [[ -d "$config/$dir" ]]; then
      cp -a "$config/$dir/." "$backup/$dir"
    fi
    mkdir -p "$config/$dir"
    cp --remove-destination "${files[@]}" "$config/$dir/"
  done
)
```

- **Neovim 0.13**. Abrí `nvim`, instalá los [plugins, herramientas y parsers](.config/nvim/README.md#instalación-y-mantenimiento) y ejecutá `:checkhealth`.
- **tmux** lee la configuración al iniciar el servidor. Si ya está abierto, ejecutá `tmux source-file "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"`.
- **Alacritty** usa FiraCode Nerd Font Mono. Abrí una ventana nueva para comprobar la fuente y los iconos.
- **Sway** usa `~/.config/sway/status.py` y `~/wallpapers/gundam-deathscythe-luna-4k.png`. Revisá [rutas y dependencias](.config/sway/README.md) antes de recargar.

## Actualizar las copias desde el equipo

Desde la raíz de dotfiles, definí `config` y ejecutá el `cp` de cada aplicación que modificaste. Revisá cada reemplazo antes de aceptarlo.

```bash
config=${XDG_CONFIG_HOME:-$HOME/.config}
cp -i "$config/nvim/"{init.lua,README.md,nvim-pack-lock.json} .config/nvim/
cp -i "$config/tmux/tmux.conf" .config/tmux/
cp -i "$config/alacritty/alacritty.toml" .config/alacritty/
cp -i "$config/sway/"{config,status.py} .config/sway/
```

Revisá `git status --short` y `git diff` antes de guardar los cambios en Git.

## XFCE Tahoe

Perfil para XFCE 4.20 con Xfwm4 en X11. Partí de un sistema con APT configurado y acceso a una sesión gráfica. Podés mantener Plasma y tu gestor de inicio de sesión. No hace falta usar la misma ruta ni el mismo usuario.

### Instalación

Desde la carpeta dotfiles, con tu usuario normal, ejecutá

```bash
bash instalar.sh --simular
bash instalar.sh
```

El instalador usa los índices locales de APT. Si están desactualizados, ejecutá antes `sudo apt-get update`. Solo pide sudo para los paquetes faltantes. Revisá la propuesta de APT. Si faltan paquetes o se requieren eliminaciones, actualizaciones o cambios del gestor de sesión, resolvelo antes de seguir. Si ya tenés todas las dependencias podés pasar directamente a la activación.

Guardá tu trabajo. Si estás en otro escritorio, cerrá sesión y elegí XFCE en X11. En el primer arranque elegí el panel predeterminado. Abrí una terminal en esta carpeta y ejecutá

```bash
bash activar.sh
bash verificar.sh
```

La activación reinicia el panel. Comprobá el menú, nombre de aplicación, miniaturas, reloj, bandeja y márgenes. Probá el zoom sobre un icono, el ocultamiento al maximizar, la agrupación de ventanas y la terminal predeterminada. Volvé a comprobarlo al iniciar sesión.

### Perfil

- MacTahoe oscuro para GTK3 y Xfwm4, botones a la izquierda, Noto Sans 10 y Papirus-Dark. Se usa Papirus local si ya existe o el paquete de Debian, cuya versión puede variar.
- Barra de 28 px con iconos automáticos, cuatro escritorios y batería si se detecta. Genmon consulta la clase de ventana cada segundo.
- Docklike centrado de 56 px con iconos de 44 px y zoom de 150 ms. En pantallas de menos de 1366 px de ancho al activar se usan 52 y 40 px. Los favoritos se toman de los lanzadores disponibles de Firefox, VSCodium, Alacritty y Thunar. Firefox y VSCodium son opcionales y se instalan por separado.
- Se conserva el fondo, el cursor y la configuración de KDE. Alacritty se selecciona como terminal de XFCE.

### Restauración

Desde esta carpeta, incluso si la moviste, ejecutá en XFCE

```bash
bash restaurar.sh
```

Si no ves el panel, usá Alt+F2 y abrí alacritty. Entrá en la carpeta y ejecutá la restauración. Si sigue detenido, ejecutá `xfce4-panel &`. No reemplaces XML durante la sesión.

Cada activación guarda una copia privada en `${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-xfce`. Conservá esa carpeta para poder restaurar el perfil. Repetir la activación conserva la copia original. Para aplicar una versión nueva, restaurá primero y volvé a activar.

La restauración vuelve a mostrar los paneles originales, conserva paneles adicionales y respeta preferencias modificadas después. Las personalizaciones de los paneles Tahoe quedan en el perfil inactivo. Los paquetes, temas, complementos inactivos y respaldos permanecen en el equipo. No sincronices los respaldos entre equipos.

### Recursos

[MacTahoe GTK de vinceliuice](https://github.com/vinceliuice/MacTahoe-gtk-theme/tree/1e45e19f510edb8cde18fa84d6cd5319f60b086b), archivo original release/MacTahoe-Dark.tar.xz. Se verifica su SHA-256 antes de extraer GTK3 y Xfwm4. El CSS propio se aplica al tema local. No se ejecutan instaladores externos.

## Nombre de la aplicación en la barra

Genmon ejecuta directamente `xfce/aplicacion.sh` desde esta carpeta cada segundo. Conservá la ruta y el permiso de ejecución. Los cambios sincronizados en ese script se ejecutan con tu usuario. Usá únicamente copias de confianza.

Si movés la carpeta, abrí las propiedades del Monitor genérico en el panel y cambiá el comando a la nueva ruta absoluta de `xfce/aplicacion.sh`. Podés probarlo desde la raíz de dotfiles con `./xfce/aplicacion.sh`. En el perfil original de la ThinkPad, `~/Tahoe-XFCE/aplicacion.sh` es un enlace de compatibilidad para el panel que ya estaba en ejecución. El perfil original es anterior al instalador y no tiene un respaldo de restauración generado por estos scripts.
