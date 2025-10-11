# Source .xprofile if present so environment is identical
if [ -f "$HOME/.xprofile" ]; then
  # shellcheck source=/dev/null
  . "$HOME/.xprofile"
fi


# Start background services
#Use this if blueman-manager does not launch from the system tray bluetooth right click menu -> display
dbus-update-activation-environment DISPLAY


blueman-applet &
/usr/lib/xdg-desktop-portal-gtk &
picom &

# Finally start i3
exec i3
