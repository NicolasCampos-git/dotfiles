# tmux

**P** significa `Ctrl + b`. Soltá el prefijo y pulsá la tecla siguiente. Las mayúsculas requieren Shift. Sin **P**, pulsá la combinación completa a la vez.

**Los atajos de cierre no piden confirmación.** Para dejar todo corriendo, usá `P d`. Volvé con `tmux attach`.

## Paneles

| Acción | Atajo |
| --- | --- |
| Abrir un panel abajo | `P h` o `Alt + Enter` |
| Abrir un panel a la derecha | `P v` o `Alt + Shift + Enter` |
| Cambiar de panel | `Ctrl + Alt + flecha` |
| Ajustar el tamaño en 5 celdas | `Ctrl + Alt + Shift + flecha` |
| Ampliar el panel o volver al tamaño anterior | `P z` |
| Cerrar el panel | `P x` o `Alt + Esc` |

Si la terminal no distingue los dos atajos con Enter, usá `P h` y `P v`.

## Ventanas y sesiones

| Acción | Ventana | Sesión |
| --- | --- | --- |
| Crear en el directorio actual | `P c` | `P C` |
| Renombrar | `P r` | `P R` |
| Ir a la anterior | `Alt + ←` | `Alt + ↑` o `P P` |
| Ir a la siguiente | `Alt + →` | `Alt + ↓` o `P N` |
| Cerrar con todo su contenido | `P k` | `P K` |

- `Alt + 1` a `Alt + 9` selecciona la ventana por número.
- `Alt + Shift + ←/→` intercambia la ventana con la vecina.
- `P s` abre la lista de sesiones.

## Copiar y pegar

1. Entrá al modo de copia con `P [`.
2. Mové el cursor con las flechas o `h j k l`.
3. Pulsá `v`, extendé la selección y pulsá `y` para copiar. Con `q` salís sin copiar.
4. Pegá en tmux con `P ]`.

El portapapeles del sistema depende del soporte y los permisos de OSC 52 en tu terminal. Podés recorrer el historial con la rueda del mouse.

## Desde la terminal

| Acción | Comando |
| --- | --- |
| Iniciar una sesión | `tmux` |
| Crear una sesión llamada trabajo | `tmux new -s trabajo` |
| Listar sesiones | `tmux ls` |
| Retomar una sesión por nombre | `tmux attach -t trabajo` |

## Configuración y ayuda

- `P q` recarga `~/.config/tmux/tmux.conf`.
- `P ?` muestra los atajos. `P :` abre la línea de comandos de tmux.
- Pulsá `Ctrl + b` dos veces para enviar esa combinación al programa del panel.

[Ver la configuración](tmux.conf) · [Restaurar](../../README.md#restaurar-configuraciones) · [Actualizar la copia](../../README.md#actualizar-las-copias-desde-el-equipo)
