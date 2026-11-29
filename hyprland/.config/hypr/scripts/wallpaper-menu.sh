#!/usr/bin/env bash
# Wallpaper picker: shows ~/wallpaper in rofi with previews and sets the choice via awww.
# The current wallpaper is symlinked to ~/.cache/current-wallpaper (used by hyprlock).

WALLDIR="$HOME/wallpaper"
CURRENT="$HOME/.cache/current-wallpaper"
LAPTOP="eDP-1"

pgrep -x awww-daemon >/dev/null || { awww-daemon & sleep 0.5; }

choice=$(find "$WALLDIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -printf '%f\n' \
    | sort \
    | while read -r f; do printf '%s\0icon\x1f%s\n' "$f" "$WALLDIR/$f"; done \
    | rofi -dmenu -i -p "Wallpaper" -show-icons -config ~/.config/rofi/config.rasi \
        -theme-str 'element-icon { size: 64px; } listview { lines: 6; }')

[ -z "$choice" ] && exit 0
img="$WALLDIR/$choice"

# Laptop fills the screen, external monitors show the whole image (like the old hyprpaper.conf).
for m in $(hyprctl monitors | awk '/^Monitor /{print $2}'); do
    resize=fit
    [ "$m" = "$LAPTOP" ] && resize=crop
    awww img "$img" -o "$m" --resize "$resize" --fill-color 000000 \
        --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1 --transition-fps 60 &
done
wait

ln -sf "$img" "$CURRENT"
