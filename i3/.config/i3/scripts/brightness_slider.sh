#!/usr/bin/env bash
# Usage: brightness up|down|set <num>
NOTIF_ID=5556
BAR_LEN=20

# generate bar
make_bar() {
  local pct=$1
  local filled=$(( (pct * BAR_LEN) / 100 ))
  local empty=$(( BAR_LEN - filled ))
  local bar=""
  for ((i=0;i<filled;i++)); do bar+="█"; done
  for ((i=0;i<empty;i++)); do bar+="░"; done
  echo "$bar"
}

case "$1" in
  up)
    brightnessctl set +5%
    ;;
  down)
    brightnessctl set 5%-
    ;;
  set)
    if [[ "$2" =~ ^[0-9]+$ ]]; then
      brightnessctl set "$2"% 
    else
      echo "Usage: brightness set <0-100>"
      exit 2
    fi
    ;;
  *)
    echo "Usage: brightness up|down|set <num>"
    exit 2
    ;;
esac

# compute percent
cur=$(brightnessctl g 2>/dev/null)
max=$(brightnessctl m 2>/dev/null)
if [ -z "$cur" ] || [ -z "$max" ]; then
  dunstify -r $NOTIF_ID "Brightness" "No backlight device found" -t 1000
  exit 1
fi
pct=$(( 100 * cur / max ))
BODY="$(make_bar $pct) ${pct}%"

dunstify -a "brightness" -r $NOTIF_ID -u normal "Brightness" "$BODY" -t 1200