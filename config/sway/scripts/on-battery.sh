#!/bin/sh
# Succeed only when running on battery: a system battery is present and no
# AC/USB power supply is online. Desktops (no battery) always fail, so
# swayidle never suspends them. Supply names (ADP1, AC, ACAD...) vary by
# machine, hence the scan by type.

has_battery=false
for d in /sys/class/power_supply/*; do
    [ -r "$d/type" ] || continue
    # Mice, keyboards etc. report their own batteries with scope=Device.
    [ "$(cat "$d/scope" 2>/dev/null)" = Device ] && continue
    case $(cat "$d/type") in
        Battery) has_battery=true ;;
        Mains|USB*) [ "$(cat "$d/online" 2>/dev/null)" = 1 ] && exit 1 ;;
    esac
done
$has_battery
