#!/usr/bin/env bash
# Fix Nemo "Open in Terminal" to use Alacritty on i3/Arch

set -e

# Check if gsettings is installed
if ! command -v gsettings &>/dev/null; then
    echo "❌ gsettings not found. Please install 'glib2' first."
    echo "Run: sudo pacman -S glib2"
    exit 1
fi

# Check if Alacritty is installed
if ! command -v alacritty &>/dev/null; then
    echo "❌ Alacritty not found. Please install it first."
    echo "Run: sudo pacman -S alacritty"
    exit 1
fi

echo "🔧 Setting Nemo terminal to Alacritty..."

# Configure gsettings keys
gsettings set org.cinnamon.desktop.default-applications.terminal exec 'alacritty'
gsettings set org.cinnamon.desktop.default-applications.terminal exec-arg '-e'

# Verify settings
TERMINAL=$(gsettings get org.cinnamon.desktop.default-applications.terminal exec)
ARG=$(gsettings get org.cinnamon.desktop.default-applications.terminal exec-arg)

if [[ "$TERMINAL" == "'alacritty'" && "$ARG" == "'-e'" ]]; then
    echo "✅ Nemo is now configured to use Alacritty for 'Open in Terminal'."
else
    echo "⚠️  Something went wrong. Please check your gsettings manually."
fi

echo "Restarting Nemo..."
nemo --quit && nohup nemo >/dev/null 2>&1 &

echo "Done!"