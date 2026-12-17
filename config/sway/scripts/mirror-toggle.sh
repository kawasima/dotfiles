#!/usr/bin/env bash
# Toggle mirroring the built-in panel onto the first external output.
# wl-mirror shows the panel full screen on the external output; closing it
# returns to the normal extended layout.
#
# While mirroring, audio goes to the HDMI/DP sink that has a monitor plugged
# in; when wl-mirror exits (via this toggle or by closing its window) the
# previous default sink is restored.

# Toggle off: the instance that started wl-mirror restores the audio.
if pkill -x wl-mirror; then
    exit 0
fi

# Built-in panel: eDP on most laptops, DSI on some tablets, LVDS on old ones.
src=$(swaymsg -t get_outputs -r |
    jq -r '[.[] | select(.active and (.name | test("^(eDP|DSI|LVDS)")))][0].name // empty')
if [[ -z $src ]]; then
    notify-send -t 2000 "Mirror" "No built-in panel found" 2>/dev/null
    exit 1
fi

dst=$(swaymsg -t get_outputs -r |
    jq -r --arg src "$src" '[.[] | select(.active and .name != $src)][0].name // empty')

if [[ -z $dst ]]; then
    notify-send -t 2000 "Mirror" "No external output connected" 2>/dev/null
    exit 1
fi

prev_sink=$(pactl get-default-sink 2>/dev/null)
hdmi_sink=$(pactl -f json list sinks 2>/dev/null | jq -r '
    [.[] | select(.name | test("HDMI"))
         | select(any(.ports[]; .availability == "available"))][0].name // empty')

if [[ -n $hdmi_sink && $hdmi_sink != "$prev_sink" ]]; then
    pactl set-default-sink "$hdmi_sink"
else
    prev_sink=
fi

wl-mirror --fullscreen-output "$dst" "$src"

# Restore only if the user hasn't picked another sink in the meantime.
if [[ -n $prev_sink && $(pactl get-default-sink 2>/dev/null) == "$hdmi_sink" ]]; then
    pactl set-default-sink "$prev_sink"
fi
