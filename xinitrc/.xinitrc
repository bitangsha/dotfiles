xrdb -merge ~/.Xresources
export XCURSOR_SIZE=36
export XCURSOR_THEME=Adwaita
feh --randomize --bg-fill ~/Pictures/Wallpapers/*
dbus-update-activation-environment DISPLAY
blueman-applet &
pasystray &
/usr/lib/xdg-desktop-portal-gtk &
picom &
#compiz --replace &
exec i3
