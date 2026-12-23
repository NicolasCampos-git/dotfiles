# Sway

`Super + Enter` abre Ghostty y `Super + d` abre Wofi. Usá `Super + 1…0` para cambiar de escritorio y `Super + r` para redimensionar. Salí del modo con Esc.

## Barra superior

La barra nativa muestra los escritorios y el modo a la izquierda. A la derecha aparecen volumen, red, CPU, RAM, temperatura, batería, hora argentina y bandeja del sistema.

- **Temperatura** en rojo desde 80 °C. Sin sensor, aparece `Temp —`.
- **Batería** en verde al cargar o completar la carga. En descarga, blanco por encima de 30 %, amarillo de 16 a 30 % y rojo hasta 15 %. Si no hay batería, se oculta.
- **Audio** mediante `wpctl` o `pactl`. Sin acceso al servicio, aparece `Vol —`.
- **Wi-Fi** con porcentaje de señal si `nmcli` dispone del dato en caché. La barra no inicia búsquedas de redes.
- **Iconos** opcionales con Fontconfig y Nerd Font o Font Awesome. Sin ellos se usan etiquetas de texto.

## Uso

1. Necesitás Sway y Python 3.9 o posterior en Linux. El [script](status.py) usa la biblioteca estándar y lee `/proc` y `/sys`. Probalo con `python3 .config/sway/status.py` desde la raíz del repositorio. Salí con Ctrl + C.
2. Revisá el [archivo de configuración](config), en especial la salida `eDP-1` y la resolución. Seguí la [restauración](../../README.md#restaurar-configuraciones) con `apps=(sway)`. Si usás otra ruta de configuración, ajustá `status_command`.
3. Para usar el fondo, ejecutá `mkdir -p ~/wallpapers` y `cp -i wallpapers/gundam-deathscythe-luna-4k.png ~/wallpapers/`.
4. Validá con `sway -C -c ~/.config/sway/config`. En una sesión de Sway, recargá con `Super + Shift + c`.
