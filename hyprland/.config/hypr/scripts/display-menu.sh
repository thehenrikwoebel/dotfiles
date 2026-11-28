#!/usr/bin/env bash
# Display mode menu (like KDE's Super+P): extend, duplicate, present, laptop only, external only.
# "Extend" restores the layout from hyprland.lua via reload; the other modes are
# applied at runtime and last until the next reload.

LAPTOP="eDP-1"

mapfile -t EXTERNALS < <(hyprctl monitors all | awk '/^Monitor /{print $2}' | grep -v "^$LAPTOP$")

if [ ${#EXTERNALS[@]} -eq 0 ]; then
    hyprctl notify 1 3000 0 "Kein externer Bildschirm angeschlossen"
    exit 0
fi

choice=$(printf '%s\n' \
    "󰍺  Erweitern" \
    "󰍹  Duplizieren" \
    "󰐯  Präsentieren (extern scharf)" \
    "󰌢  Nur Laptop" \
    "󰶐  Nur externer Bildschirm" \
    | rofi -dmenu -i -p "Bildschirm" -config ~/.config/rofi/config.rasi)

[ -z "$choice" ] && exit 0

# Presenting: the external screen keeps its native resolution and everything else mirrors it.
if [[ "$choice" == *Präsentieren* ]]; then
    source_mon="${EXTERNALS[0]}"
    if [ ${#EXTERNALS[@]} -gt 1 ]; then
        source_mon=$(printf '%s\n' "${EXTERNALS[@]}" | rofi -dmenu -i -p "Präsentieren auf" -config ~/.config/rofi/config.rasi)
        [ -z "$source_mon" ] && exit 0
    fi
fi

# Start every mode from the configured layout so modes don't stack on each other.
hyprctl reload >/dev/null
sleep 0.5

lua=""
case "$choice" in
    *Erweitern*)
        exit 0
        ;;
    *Duplizieren*)
        for m in "${EXTERNALS[@]}"; do
            lua+="hl.monitor({ output = \"$m\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$LAPTOP\" }) "
        done
        ;;
    *Präsentieren*)
        for m in "$LAPTOP" "${EXTERNALS[@]}"; do
            [ "$m" = "$source_mon" ] && continue
            lua+="hl.monitor({ output = \"$m\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$source_mon\" }) "
        done
        ;;
    *"Nur Laptop"*)
        for m in "${EXTERNALS[@]}"; do
            lua+="hl.monitor({ output = \"$m\", disabled = true }) "
        done
        ;;
    *"Nur extern"*)
        lua="hl.monitor({ output = \"$LAPTOP\", disabled = true })"
        ;;
esac

hyprctl eval "$lua"
