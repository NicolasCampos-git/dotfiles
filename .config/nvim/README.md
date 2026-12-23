# Neovim 0.13

Abrí Alacritty, entrá en la raíz del proyecto y ejecutá `nvim`. El directorio de trabajo define el alcance de las búsquedas. Toda la configuración está en `init.lua`. Para editarla, usá `:edit $MYVIMRC` y reiniciá con `:restart`.

## Atajos

En modo normal, pulsá **Espacio** y esperá 200 ms para ver el menú. Las letras se pulsan en orden.

| Después de Espacio | Acción |
| --- | --- |
| `e` / `s` | Explorador / guardar |
| `ff` / `fg` | Buscar archivos / texto del proyecto |
| `fb` / `fr` | Buffers / archivos recientes |
| `gd` | Revisar cambios de Git |
| `cf` / `ca` | Formatear / acciones de código |
| `cr` / `cd` | Renombrar símbolo / ir a definición |
| `dd` / `dl` | Diagnóstico actual / lista de diagnósticos |

En modo normal y dentro de la terminal, usá estos atajos sin pulsar Espacio.

| Atajo | Acción |
| --- | --- |
| `Ctrl-h` / `Ctrl-l` | Ir a la izquierda / derecha entre el árbol y el código |
| `Ctrl-j` / `Ctrl-k` | Ir abajo / arriba entre el código y la terminal |
| `Ctrl-/` | Abrir, ocultar o recuperar la terminal de la pestaña sin detener sus procesos |

Estos atajos tienen prioridad sobre los del shell. Para limpiar la pantalla, usá `clear`.

- **Nativos**. `K` muestra documentación, `grr` busca referencias, `[d` y `]d` recorren diagnósticos y `Ctrl-o` vuelve al salto anterior. En inserción, `Ctrl-x Ctrl-o` solicita completado, `Ctrl-n` y `Ctrl-p` recorren opciones y `Ctrl-y` acepta.
- **Explorador**. Usá `a` para crear, `r` para renombrar, `x` y `p` para mover, `d` para eliminar y `g?` para consultar las acciones.
- **Git**. En CodeDiff, elegí un archivo con Enter y recorré los bloques con `]c` y `[c`. Cerrá la pestaña con `:tabclose`. W12 indica que cambió tanto el buffer como el archivo en disco. Elegí OK para conservar el buffer. Antes de guardar, leé el archivo en otra terminal. Integrá los cambios externos que quieras conservar y evitá forzar la escritura.
- **Terminal**. `Ctrl-\` seguido de `Ctrl-n` vuelve al modo normal. Usá `exit` para terminar el shell.

## Plugins y dependencias

- **neovim-ayu** aplica Ayu Dark. **which-key.nvim** muestra los atajos. **nvim-tree.lua** y **nvim-web-devicons** muestran archivos e iconos.
- **telescope.nvim** usa **plenary.nvim** y ripgrep. **codediff.nvim** descarga su biblioteca nativa en el primer uso y después de actualizarse.
- **nvim-lspconfig** aporta configuraciones al cliente nativo. **mason.nvim** gestiona herramientas, **conform.nvim** formatea solo a pedido y **nvim-treesitter** gestiona parsers.
- El equipo usa Git, curl, tar, gzip, unzip, compilador C, ripgrep en `~/.local/bin`, Node/npm mediante nvm y Ruby/Bundler mediante rbenv. Alacritty usa FiraCode Nerd Font Mono de 13 puntos.
- Si hay `.nvmrc`, ejecutá `nvm use` antes de abrir Neovim. El editor hereda el Node activo. Para versiones distintas, abrí sesiones separadas.
- rbenv elige Ruby según el archivo `.ruby-version` de cada proyecto. Asegurate de tener Ruby LSP en cada versión. Detecta RuboCop en el bundle y puede crear `.ruby-lsp/` y ejecutar Bundler para instalar o actualizar dependencias al abrir un proyecto.
- Prettier prioriza la instalación local. ESLint requiere configuración y dependencias del proyecto. ShellCheck funciona a través de bashls.

## Instalación y mantenimiento

En el primer inicio, revisá y confirmá la instalación de plugins que propone `vim.pack`. Guardá `nvim-pack-lock.json` junto a `init.lua`. El archivo fija revisiones de plugins. Las herramientas externas y los parsers se instalan por separado.

En una instalación nueva, ejecutá primero el comando de Mason y esperá a que termine antes de instalar los parsers. Lua, Markdown y markdown_inline vienen con esta versión de Neovim.

```vim
:MasonInstall tree-sitter-cli typescript-language-server eslint-lsp bash-language-server shellcheck shfmt prettier
:TSInstall ruby javascript typescript tsx bash html css json yaml
:CodeDiff install
```

Si falta un parser, el archivo se abre sin resaltado de Treesitter y aparece un aviso por lenguaje y sesión. Instalalo con `:TSInstall css` (reemplazá `css` por el parser indicado), esperá a que termine y reabrí el archivo.

Para actualizar, ejecutá `:packupdate`, revisá la propuesta y usá `:write` para aceptarla o `:quit` para descartarla. Tras actualizar nvim-treesitter, reiniciá con `:restart` y ejecutá `:TSUpdate` para alinear los parsers con el plugin. Revisá las herramientas en `:Mason` y consultá las acciones con `g?`.

Después de probar cambios, actualizá las copias manualmente siguiendo el README principal de la carpeta dotfiles.

### Versiones comprobadas el 21 de diciembre de 2026

| Componente | Versión de referencia |
| --- | --- |
| Neovim / Alacritty | 0.13.0 / 0.15.1 |
| Ruby | 3.1.2 y 4.0.10 |
| Ruby LSP / RuboCop | 0.26.11 / 1.93.0 |
| Node.js / npm | 26.15.1 / 11.21.3 |
| TypeScript Language Server / TypeScript incluido | 6.1.0 / 6.0.3 |
| eslint-lsp / Prettier | 4.10.0 / 3.10.3 |
| Bash Language Server / ShellCheck / shfmt | 5.8.1 / 0.11.0 / 3.15.0 |
| tree-sitter-cli / ripgrep | 0.27.3 / 14.1.1 |

## Cómo ampliar `init.lua`

1. **Atajo**. Agregá una línea como `map("n", "<leader>fh", find.help_tags, { desc = "Find help" })` al final. Which-key lee la descripción.
2. **Plugin**. Añadí la URL de GitHub a `vim.pack.add`, antes de los plugins que dependan de él. Reiniciá y agregá su configuración si corresponde.
3. **Lenguaje**. Consultá `:help lspconfig-all`, instalá el servidor y agregá su identificador a `vim.lsp.enable`. Instalá el parser con `:TSInstall` y añadí el tipo de archivo a la lista de Treesitter. Comprobalo con `:set filetype?`.
4. **Formateador**. Instalá el ejecutable y añadí su entrada en `formatters_by_ft`, por ejemplo `lua = { "stylua" },`. Verificá con `:ConformInfo`.

## Diagnóstico y límites conocidos

Usá `:checkhealth`, `:checkhealth vim.lsp`, `:ConformInfo` y `:messages`. Para aislar problemas, iniciá con `nvim --clean`.

- Una prueba anterior con TypeScript 7.1.2 registró que faltaba `tsserver.js`. La auditoría verificó navegación, completado y diagnósticos con TypeScript 6.0.3 incluido en el servidor. Quedó pendiente repetir la prueba con 7.1.2.
- Plenary usa internamente `vim.F.if_nil`, obsoleta desde Neovim 0.13. Revisá su actualización antes de migrar a 0.15.
- El chequeo headless no encontró protocolo gráfico ni proveedor de portapapeles. Los registros del sistema `"+` y `"*` requieren un proveedor como xclip en X11.
- También faltan proveedores externos de Node, Python, Perl y Ruby, herramientas opcionales de Mason, fd y mini.icons. Esta configuración usa LSP nativo, ripgrep y nvim-web-devicons.
