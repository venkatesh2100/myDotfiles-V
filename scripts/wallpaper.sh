#!/usr/bin/env bash

WALLDIR="$HOME/Pictures/walls"
CACHEDIR="$HOME/.cache/wall-thumbs"
LAST="$HOME/.cache/last_wallpaper"

mkdir -p "$CACHEDIR" "$(dirname "$LAST")"

# Stop the current static wallpaper process
stop_swaybg() {
  pkill -x swaybg 2>/dev/null || true
}

# Generate thumbnail previews for Rofi
generate_thumbnail() {
  local file="$1"
  local base
  local thumb
  local ext

  base=$(basename "$file")
  thumb="$CACHEDIR/${base%.*}.png"
  ext="${file##*.}"
  ext="${ext,,}"

  if [[ ! -f "$thumb" || "$file" -nt "$thumb" ]]; then
    if [[ "$ext" == "mp4" ]]; then
      ffmpeg -y -loglevel error -i "$file" \
        -vf "thumbnail,scale=400:400:force_original_aspect_ratio=increase,crop=400:400" \
        -frames:v 1 "$thumb" 2>/dev/null
    else
      magick "$file[0]" \
        -resize '400x400^' \
        -gravity center \
        -crop 400x400+0+0 +repage \
        "$thumb" 2>/dev/null ||
        convert "$file[0]" \
          -resize '400x400^' \
          -gravity center \
          -crop 400x400+0+0 +repage \
          "$thumb" 2>/dev/null
    fi
  fi

  [[ -f "$thumb" ]] && printf '%s' "$thumb"
}

# Apply a static wallpaper
apply_static() {
  local wp="$1"

  if ! command -v swaybg >/dev/null 2>&1; then
    notify-send "Wallpaper error" "swaybg is not installed"
    return 1
  fi

  stop_swaybg

  swaybg -i "$wp" -m fill >/dev/null 2>&1 &
  sleep 0.3

  if ! pgrep -x swaybg >/dev/null 2>&1; then
    notify-send "Wallpaper error" "Failed to start swaybg"
    return 1
  fi
}

# Apply an animated wallpaper
apply_animated() {
  local wp="$1"

  if ! command -v gslapper >/dev/null 2>&1; then
    notify-send "Wallpaper error" "gslapper is not installed"
    return 1
  fi

  # Stop any existing animated wallpaper process
  pkill -x gslapper 2>/dev/null || true

  gslapper "*" "$wp" -o loop >/dev/null 2>&1 &
}

# Restore the last wallpaper at startup
if [[ "${1:-}" == "restore" ]]; then
  if [[ ! -f "$LAST" ]]; then
    exit 0
  fi

  wp=$(<"$LAST")

  if [[ ! -f "$wp" ]]; then
    notify-send "Wallpaper error" "Saved wallpaper not found: $wp"
    exit 1
  fi

  ext="${wp##*.}"
  ext="${ext,,}"

  if [[ "$ext" == "mp4" ]]; then
    apply_animated "$wp"
  else
    apply_static "$wp"
  fi

  exit $?
fi

# Verify wallpaper directory
if [[ ! -d "$WALLDIR" ]]; then
  notify-send "Wallpaper error" "Directory not found: $WALLDIR"
  exit 1
fi

# Build the wallpaper list, including nested directories
mapfile -d '' files < <(
  find "$WALLDIR" -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" \
    -o -iname "*.png" -o -iname "*.webp" \
    -o -iname "*.mp4" \) -print0
)

if ((${#files[@]} == 0)); then
  notify-send "Wallpaper" "No wallpapers found in $WALLDIR"
  exit 1
fi

# Rofi displays filenames and thumbnail icons.
# The selected index maps back to the original full file path.
selected_index=$(
  for file in "${files[@]}"; do
    thumb=$(generate_thumbnail "$file")
    name="${file#"$WALLDIR"/}"

    if [[ -n "$thumb" ]]; then
      printf '%s\0icon\x1f%s\n' "$name" "$thumb"
    else
      printf '%s\n' "$name"
    fi
  done | rofi -dmenu \
    -theme "$HOME/.config/rofi/wallpaper.rasi" \
    -i -p "Wallpaper" -show-icons -format i
  # done | rofi -dmenu -i -p "Wallpaper" -show-icons -format i
)

# Exit if the picker was cancelled
[[ "$selected_index" =~ ^[0-9]+$ ]] || exit 0

if ((selected_index >= ${#files[@]})); then
  exit 1
fi

wp="${files[$selected_index]}"

if [[ ! -f "$wp" ]]; then
  notify-send "Wallpaper error" "Selected file does not exist"
  exit 1
fi

# Save selected wallpaper for startup restoration
printf '%s\n' "$wp" >"$LAST"

ext="${wp##*.}"
ext="${ext,,}"

# Apply wallpaper
if [[ "$ext" == "mp4" ]]; then
  notify-send "Wallpaper" "Applying animated wallpaper: $(basename "$wp")"
  apply_animated "$wp" || exit 1
else
  apply_static "$wp" || exit 1
  notify-send "Wallpaper" "Applied: $(basename "$wp")"
fi

# Generate colors and restart Dunst after Matugen finishes
if command -v matugen >/dev/null 2>&1; then
  if matugen image "$wp"; then
    if command -v dunst >/dev/null 2>&1; then
      pkill -x dunst 2>/dev/null || true
      dunst >/dev/null 2>&1 &
    fi
  else
    notify-send "Wallpaper warning" "Wallpaper applied, but Matugen failed"
  fi
fi
