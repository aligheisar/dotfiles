if [[ "$(tty 2>/dev/null)" == "/dev/tty1" ]] && ! pgrep -x Hyprland >/dev/null 2>&1; then
    exec start-hyprland -- --locked-cmd "hyprlock --grace 0"
fi
