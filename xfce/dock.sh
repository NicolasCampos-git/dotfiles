row=lower
key=/panels/panel-$bottom
prop position string 'p=10;x=0;y=0'
prop position-locked bool true
prop autohide-behavior uint 1
prop length uint 1
prop length-adjust bool true
width=$(xrandr --current | awk '/ connected/ {for(i=1;i<=NF;i++) if($i~/^[0-9]+x[0-9]+[+-]/){split($i,a,"x"); if(!w||a[1]+0<w)w=a[1]+0}}END{print w+0}')
size=44
if ((width && width<1366)); then size=40; fi
prop size uint "$((size+12))"
prop icon-size uint "$size"
plugin showdesktop
plugin separator
plugin docklike
pins=''
for group in 'firefox-esr firefox' 'com.visualstudio.CodeOSS codium' Alacritty thunar; do
 for app in $group; do
  if [[ -s /usr/share/applications/$app.desktop || -s ${XDG_DATA_HOME:-$HOME/.local/share}/applications/$app.desktop ]]; then
   pins+="$app;"
   break
  fi
 done
done
printf '[user]\nforceIconSize=true\niconSize=%s\nindicatorStyle=1\npinned=%s\n' "$size" "$pins" > "$panel/docklike-$id.rc"
plugin separator
plugin directorymenu
prop base-directory string "$HOME"
put "$P" /panels/panel-$bottom/plugin-ids array "${lower[*]}"
