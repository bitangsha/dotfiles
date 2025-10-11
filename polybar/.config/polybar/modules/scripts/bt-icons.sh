#!/usr/bin/env bash
# bt-icons.sh — show connected Bluetooth device icons + battery for polybar
# Requirements: bluetoothctl (BlueZ), bash, awk, sed
# Save as ~/.config/polybar/modules/scripts/bt-icons.sh and `chmod +x` it.

# ------------------ Icons (Nerd Font) ------------------
ICON_GAMEPAD=""
ICON_MOUSE=""
ICON_HEADSET=""
ICON_KEYBOARD=""
ICON_PHONE=""
ICON_OTHER=""

# ------------------ Helpers ------------------
choose_icon() {
  case "$1" in
    controller) printf "%s" "$ICON_GAMEPAD";;
    mouse)      printf "%s" "$ICON_MOUSE";;
    headset)    printf "%s" "$ICON_HEADSET";;
    keyboard)   printf "%s" "$ICON_KEYBOARD";;
    phone)      printf "%s" "$ICON_PHONE";;
    *)          printf "%s" "$ICON_OTHER";;
  esac
}

# ------------------ Get device list ------------------
# tolerate missing devices command failures
mapfile -t devices < <(bluetoothctl devices 2>/dev/null | awk '{print $2}' || true)

output_items=()

for mac in "${devices[@]}"; do
  [[ -z "$mac" ]] && continue

  info=$(bluetoothctl info "$mac" 2>/dev/null)
  # If info is empty, skip
  [[ -z "$info" ]] && continue

  connected=$(printf "%s\n" "$info" | awk -F': ' '/Connected/ {print $2}' | tr -d '\r')
  [[ "$connected" != "yes" ]] && continue

  # Alias / Name
  alias=$(printf "%s\n" "$info" | awk -F': ' '/Alias|Name/ {print $2; exit}' | sed 's/\r//g' | sed 's/^ *//;s/ *$//')
  icon_field=$(printf "%s\n" "$info" | awk -F': ' '/Icon/ {print tolower($2); exit}' | sed 's/\r//g' | sed 's/^ *//;s/ *$//')

  # ------------------ improved battery parsing ------------------
  raw_batt_line=$(printf "%s\n" "$info" | awk -F': ' '/Battery Percentage|Battery Level|Battery/ {print $2; exit}' | tr -d '\r' | sed 's/^ *//;s/ *$//')
  battery=""
  if [[ -n "$raw_batt_line" ]]; then
    # 1) prefer number inside parentheses, e.g. "0x64 (100)" -> 100
    if [[ "$raw_batt_line" =~ \(([0-9]{1,3})\) ]]; then
      battery="${BASH_REMATCH[1]}%"
    # 2) else if it's a hex like 0x64 or 0X64, convert to decimal
    elif [[ "$raw_batt_line" =~ 0[xX]([0-9a-fA-F]+) ]]; then
      hexpart="${BASH_REMATCH[0]}"
      # convert hex to decimal safely
      dec=$(printf "%d" "$hexpart" 2>/dev/null)
      if [[ -n "$dec" ]]; then
        battery="${dec}%"
      fi
    # 3) else extract first plain decimal number
    elif [[ "$raw_batt_line" =~ ([0-9]{1,3}) ]]; then
      battery="${BASH_REMATCH[1]}%"
    fi
  fi

  # sanity clamp 0-100
  if [[ -n "$battery" ]]; then
    num=${battery%\%}
    if ! [[ "$num" =~ ^[0-9]+$ ]] || (( num < 0 )) || (( num > 100 )); then
      battery=""
    fi
  fi
  # ------------------ end battery parsing ------------------

  # Heuristic device type detection
  devtype="other"

  if [[ -n "$icon_field" ]]; then
    case "$icon_field" in
      *mouse*) devtype="mouse";;
      *keyboard*) devtype="keyboard";;
      *headset*|*audio*|*headphones*|*headphone*) devtype="headset";;
      *joystick*|*gamepad*|*controller*|*pad*) devtype="controller";;
      *phone*|*mobile*) devtype="phone";;
    esac
  fi

  name_lc=$(printf "%s" "$alias" | tr '[:upper:]' '[:lower:]')
  if [[ "$devtype" == "other" ]]; then
    case "$name_lc" in
      *playstation*|*ps4*|*ps5*|*dualshock*|*dualsense*|*xbox*|*stadia*|*gamepad*|*controller*|*switch*|*joy-con*) devtype="controller";;
      *mouse*|*mx\ master*|*mxmaster*|*g502*|*g703*|*logitech*|*logi*) devtype="mouse";;
      *headset*|*headphones*|*airpods*|*earbuds*|*beoplay*|*wh-1000xm*|*quietcomfort*|*earbud*) devtype="headset";;
      *keyboard*|*kbd*|*mechanical*|*k380*|*keychron*) devtype="keyboard";;
      *phone*|*pixel*|*iphone*|*samsung*|*oneplus*|*mobile*|*nokia*) devtype="phone";;
      *) devtype="other";;
    esac
  fi

  icon=$(choose_icon "$devtype")

  if [[ -n "$battery" ]]; then
    item="${icon} ${battery}"
  else
    item="${icon}"
  fi

  output_items+=("$item")
done

# Print joined output (two spaces between items for nicer spacing)
if [ ${#output_items[@]} -gt 0 ]; then
  printf "%s\n" "$(IFS='  '; echo "${output_items[*]}")"
else
  # print empty string so Polybar can hide the module (use format-empty in config)
  printf "\n"
fi

exit 0
