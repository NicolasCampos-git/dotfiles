name=Dotfiles-Tahoe-${b##*-}
theme=$HOME/.themes/$name
mkdir -p "$HOME/.themes"
mkdir "$theme"
tar -xJf recursos/MacTahoe-Dark.tar.xz --no-same-owner --strip-components=1 -C "$theme" MacTahoe-Dark/{gtk-3.0,xfwm4}
sed "s/panel-TOP/panel-$top/g;s/panel-BOTTOM/panel-$bottom/g;s/clock-CLOCK/clock-$clock/g" xfce/panel.css > "$theme/gtk-3.0/panel.css"
for f in "$theme"/gtk-3.0/gtk{,-dark}.css; do
 sed -i '1i@import url("panel.css");' "$f"
done
setval xsettings /Net/ThemeName string "$name"
setval xsettings /Net/IconThemeName string Papirus-Dark
setval xsettings /Gtk/FontName string 'Noto Sans 10'
setval xsettings /Gtk/DecorationLayout string 'close,minimize,maximize:'
setval xfwm4 /general/theme string "$name"
setval xfwm4 /general/button_layout string 'CHM|'
setval xfwm4 /general/title_font string 'Noto Sans Bold 10'
setval xfwm4 /general/workspace_count int 4
change /panels/dark-mode bool true
if [[ -f $helper ]]; then grep '^TerminalEmulator=' "$helper" > "$b/terminal" || :; else touch "$b/terminal"; fi
terminal 'TerminalEmulator=alacritty'
