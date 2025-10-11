#!/usr/bin/env bash
# rofi-power-menu
# Simple Rofi menu for lock/logout/reboot/shutdown (i3 / Arch)

ROFI_BIN="$(command -v rofi)" || { echo "rofi not found"; exit 1; }

# Menu items
options="󰌾  Lock
  Logout
  Shutdown
  Reboot"

chosen="$(echo -e "$options" | $ROFI_BIN -dmenu -i -p "Power" -theme-str 'window {width: 30%;}' )"

# helper: confirmation with rofi
confirm() {
  local q="$1"
  echo -e "No\nYes" | $ROFI_BIN -dmenu -p "$q" -i -theme-str 'window {width: 25%;}'
}

# pick lock command (try several)
lock_cmd=""
if command -v betterlockscreen >/dev/null 2>&1; then
  lock_cmd="betterlockscreen -l"
elif command -v i3lock >/dev/null 2>&1; then
  # example: plain black screen. Customize as desired.
  lock_cmd="i3lock -c 000000"
elif command -v swaylock >/dev/null 2>&1; then
  lock_cmd="swaylock"
else
  lock_cmd=""
fi

case "$chosen" in
  *Lock*)
    if [ -n "$lock_cmd" ]; then
      $lock_cmd &
    else
      notify-send "Lock command not found" "Install i3lock, betterlockscreen or swaylock"
    fi
    ;;
  *Logout*)
    # i3-msg exit logs out of i3. If you use a different session command change it.
    # Confirm logout
    ans="$(confirm 'Logout?')"
    if [[ "$ans" == "Yes" ]]; then
      i3-msg exit
    fi
    ;;
  *Shutdown*)
    ans="$(confirm 'Shutdown the system?')"
    if [[ "$ans" == "Yes" ]]; then
      # Try graceful systemctl; polkit may prompt if required.
      systemctl poweroff
    fi
    ;;
  *Reboot*)
    ans="$(confirm 'Reboot the system?')"
    if [[ "$ans" == "Yes" ]]; then
      systemctl reboot
    fi
    ;;
  *)
    # Cancel or closed menu — do nothing
    ;;
esac

exit 0
