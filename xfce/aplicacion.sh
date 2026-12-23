#!/bin/bash
id=$(xprop -root _NET_ACTIVE_WINDOW 2>/dev/null)
id=${id##* }
name=Escritorio
if [[ $id =~ ^0x[[:xdigit:]]+$ && $id != 0x0 ]]; then
  cls=$(xprop -id "$id" WM_CLASS 2>/dev/null)
  if [[ $cls =~ ,\ \"([^\"]+)\" ]]; then
    name=${BASH_REMATCH[1]}
    case ${name,,} in
      xfdesktop|xfce4-panel) name=Escritorio ;;
      firefox*) name=Firefox ;;
      code-oss|codeoss) name='Code OSS' ;;
      *) name=${name##*.}; name=${name^} ;;
    esac
  fi
fi
name=${name//[^[:alnum:].+_ -]/}
if (( ${#name} > 20 )); then name="${name:0:19}…"; fi
printf '<txt><b>%s</b></txt>\n' "${name:-Escritorio}"
