#!/usr/bin/env bash
# rofi-webapps.sh
# A tiny webapp launcher for rofi. Uses --app=URL for Chromium-family browsers.
# Usage: rofi-webapps.sh

# -------------------------
# Config: add or edit items
# Format: "Menu Label|https://example.com"
# -------------------------
WEBAPPS=(
  "ChatGPT|https://chat.openai.com/"
  "WhatsApp|https://web.whatsapp.com/"
  "Gmail|https://mail.google.com/mail/u/0/#inbox"
  "Google Calendar|https://calendar.google.com/"
  "Google Drive|https://drive.google.com/drive/my-drive"
  "Notion|https://www.notion.so/"
  "Slack|https://app.slack.com/client/"
  "Discord|https://discord.com/channels/@me"
  "Trello|https://trello.com/"
  "YouTube Music|https://music.youtube.com/"
  "Udemy|https://www.udemy.com/home/my-courses/learning/"
)

# Optional: custom extra commands (local apps or .desktop names)
CUSTOMS=(
  # "Open in Browser Profile|https://chat.openai.com/|Profile=Work"
)

# -------------------------
# End of config
# -------------------------

# Detect a chromium-family browser that supports --app
BROWSER_CMD=""
for b in chromium brave google-chrome google-chrome-stable chromium-browser; do
  if command -v "$b" >/dev/null 2>&1; then
    BROWSER_CMD="$b"
    break
  fi
done

# If no chromium-family, try generic browsers (will not get app mode)
if [ -z "$BROWSER_CMD" ]; then
  if command -v firefox >/dev/null 2>&1; then
    BROWSER_CMD="firefox"
  elif command -v xdg-open >/dev/null 2>&1; then
    BROWSER_CMD="xdg-open"
  fi
fi

# Build rofi menu list
MENU_ITEMS=()
for item in "${WEBAPPS[@]}"; do
  label="${item%%|*}"
  MENU_ITEMS+=("$label")
done

# Show rofi
CHOICE=$(printf '%s\n' "${MENU_ITEMS[@]}" \
  | rofi -dmenu -i -p "Webapps" -width 30 -lines 12)

[ -z "$CHOICE" ] && exit 0

# find the URL for the chosen label
URL=""
for item in "${WEBAPPS[@]}"; do
  label="${item%%|*}"
  addr="${item#*|}"
  if [ "$label" = "$CHOICE" ]; then
    URL="$addr"
    break
  fi
done

# If not found, exit
[ -z "$URL" ] && exit 1

# Launch: prefer --app for chromium-like browsers
launch_with_chrome_app() {
  # If you want a specific profile use --profile-directory="Profile 1"
  # Keep window position separate with --new-window vs --app
  "$BROWSER_CMD" --app="$URL" >/dev/null 2>&1 &
}

launch_default() {
  if [ "$BROWSER_CMD" = "firefox" ]; then
    # FireFox doesn't have --app; open new window and strip toolbar with --new-window (best-effort)
    firefox --new-window "$URL" >/dev/null 2>&1 &
  else
    # fallback to xdg-open or browser default
    xdg-open "$URL" >/dev/null 2>&1 &
  fi
}

# Decide which launcher
if command -v "$BROWSER_CMD" >/dev/null 2>&1 && [[ "$BROWSER_CMD" =~ chromium|chrome|brave ]]; then
  launch_with_chrome_app
else
  launch_default
fi

exit 0
