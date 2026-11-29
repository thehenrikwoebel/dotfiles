#!/usr/bin/env bash
# Wallpaper picker: lists ~/wallpaper with previews in rofi and sets the choice via awww.
# Navigate with ↑/↓ or j/k, apply with Enter or Space, close with Esc or q.
# The current wallpaper is symlinked to ~/.cache/current-wallpaper (used by hyprlock).

WALLDIR="$HOME/wallpaper"
CURRENT="$HOME/.cache/current-wallpaper"
THUMBS="$HOME/.cache/wallpaper-thumbs"
LAPTOP="eDP-1"

awww query >/dev/null 2>&1 || { awww-daemon & sleep 0.5; }
mkdir -p "$THUMBS"

mapfile -t walls < <(find "$WALLDIR" -maxdepth 1 -type f \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) -printf '%f\n' | sort)
[ ${#walls[@]} -eq 0 ] && { hyprctl notify 1 3000 0 "Keine Wallpaper in $WALLDIR"; exit 0; }

# rofi doesn't reliably preselect rows beyond the first page, so the list is rotated to start
# at the current wallpaper (the order stays the same and wraps around).
current=$(basename "$(readlink "$CURRENT" 2>/dev/null)")
for i in "${!walls[@]}"; do
    [ "${walls[$i]}" = "$current" ] && walls=("${walls[@]:$i}" "${walls[@]:0:$i}") && break
done

# Small cached previews keep rofi fast; regenerated when the wallpaper changes.
entries=""
for f in "${walls[@]}"; do
    thumb="$THUMBS/${f%.*}.png"
    if [ ! -f "$thumb" ] || [ "$WALLDIR/$f" -nt "$thumb" ]; then
        magick "$WALLDIR/$f[0]" -resize 640x400^ -gravity center -extent 640x400 "$thumb"
    fi
    entries+="${f%.*}\0icon\x1f$thumb\n"
done

idx=$(printf "$entries" | rofi -dmenu -format i \
    -theme ~/.config/rofi/wallpaper.rasi \
    -kb-remove-char-back "BackSpace" \
    -kb-accept-entry "Return,KP_Enter,space" \
    -kb-row-up "" -kb-row-down "" \
    -kb-element-prev "Up,k,ISO_Left_Tab" -kb-element-next "Down,j,Tab" \
    -kb-cancel "Escape,q")

[ -z "$idx" ] && exit 0
img="$WALLDIR/${walls[$idx]}"

# Laptop fills the screen, external monitors show the whole image.
for m in $(hyprctl monitors | awk '/^Monitor /{print $2}'); do
    resize=fit
    [ "$m" = "$LAPTOP" ] && resize=crop
    awww img "$img" -o "$m" --resize "$resize" --fill-color 000000 \
        --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1 --transition-fps 60 &
done
wait

ln -sf "$img" "$CURRENT"
