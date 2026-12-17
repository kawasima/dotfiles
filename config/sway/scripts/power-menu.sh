#!/usr/bin/env bash
# Power menu (wofi), bound to the power button in the sway config.

lock="󰌾  ロック"
suspend="󰤄  サスペンド"
logout="󰍃  ログアウト"
reboot="󰜉  再起動"
poweroff="󰐥  シャットダウン"

pgrep -x wofi >/dev/null && exit 0

choice=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$poweroff" |
    wofi --dmenu --prompt "Power" --width 320 --height 280 --cache-file /dev/null)

case $choice in
    "$lock")     ~/.config/sway/scripts/lock.sh ;;
    "$suspend")  systemctl suspend ;;          # swayidle locks before sleeping
    "$logout")   swaymsg exit ;;
    "$reboot")   systemctl reboot ;;
    "$poweroff") systemctl poweroff ;;
esac
