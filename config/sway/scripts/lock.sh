#!/usr/bin/env bash
# Lock the session over a blurred, darkened snapshot of each output.
# Colours and indicator come from ~/.config/swaylock/config.
# Falls back to the plain colour background if capturing or blurring fails.

pgrep -x swaylock >/dev/null && exit 0

dir="${XDG_RUNTIME_DIR:-/tmp}/swaylock"     # tmpfs, readable by this user only
mkdir -p -m 700 "$dir"
trap 'rm -f "$dir"/*' EXIT

args=()
for out in $(swaymsg -t get_outputs -r | jq -r '.[] | select(.active) | .name'); do
    raw="$dir/$out.ppm" img="$dir/$out.png"
    # Downscale -> blur -> upscale is much faster than blurring full size.
    grim -t ppm -o "$out" "$raw" 2>/dev/null &&
    ffmpeg -loglevel error -y -i "$raw" \
        -vf "scale=iw/4:ih/4,gblur=sigma=5,scale=iw*4:ih*4:flags=bicubic,eq=brightness=-0.12:saturation=0.9" \
        -compression_level 0 "$img" &&
    args+=(--image "$out:$img")
done

# -f (daemonize, from the config) returns once the screen is locked, so the
# images can be removed afterwards and swayidle's before-sleep can wait on it.
swaylock "${args[@]}"
