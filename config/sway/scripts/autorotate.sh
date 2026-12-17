#!/usr/bin/env bash
# Rotate the built-in panel to follow the accelerometer (needs iio-sensor-proxy).
# Touch and stylus follow automatically because they are map_to_output'd to it.
#
# Rotation lock: while $lock exists, orientation changes are ignored
# (toggled by `autorotate.sh toggle`, bound in the sway config).

output=DSI-1
lock="${XDG_RUNTIME_DIR:-/tmp}/sway-rotation-lock"

# iio-sensor-proxy orientation -> sway transform for $output (GPD Pocket 3,
# measured): the panel is natively portrait, so the laptop pose is 90.
declare -A transform=(
    [right-up]=90     # laptop pose
    [normal]=0        # turned 90° left  (portrait)
    [left-up]=270     # upside down
    [bottom-up]=180   # turned 90° right (portrait)
)

if [[ $1 == toggle ]]; then
    if [[ -e $lock ]]; then rm -f "$lock"; msg="Auto-rotate: on"
    else touch "$lock"; msg="Auto-rotate: locked"; fi
    command -v notify-send >/dev/null && notify-send -t 1500 "$msg"
    exit 0
fi

command -v monitor-sensor >/dev/null || { echo "monitor-sensor not found (install iio-sensor-proxy)" >&2; exit 1; }

# monitor-sensor prints "... (orientation: normal)" once, then
# "Accelerometer orientation changed: left-up" on every change.
stdbuf -oL monitor-sensor --accel |
    grep --line-buffered -oE 'orientation(: | changed: )(normal|left-up|right-up|bottom-up)' |
    while read -r line; do
        [[ -e $lock ]] && continue
        t=${transform[${line##* }]}
        [[ -n $t ]] && swaymsg -q output "$output" transform "$t"
    done
