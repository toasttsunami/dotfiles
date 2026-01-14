#!/usr/bin/env bash
set -euo pipefail

# power-menu.sh
# Usage:
#   power-menu.sh menu    -> show UI menu and perform chosen action
#   power-menu.sh status  -> simple icon text for Waybar (called periodically)

# detect launcher (wofi -> rofi -> bemenu -> dmenu)
pick_launcher() {
  for cmd in wofi rofi bemenu dmenu; do
    if command -v "$cmd" >/dev/null 2>&1; then
      echo "$cmd"
      return 0
    fi
  done
  echo ""
  return 1
}

show_menu() {
  options=(" Power off" " Reboot" " Logout" " Cancel")
  launcher=$(pick_launcher)

  if [ -z "$launcher" ]; then
    # fallback to simple terminal prompt
    printf "%s\n" "${options[@]}"
    read -rp "Choose (Power off / Reboot / Logout / Cancel): " choice
    printf "%s" "$choice"
    return
  fi

  case "$launcher" in
    wofi) printf "%s\n" "${options[@]}" | wofi --show dmenu -p "Power" ;;
    rofi) printf "%s\n" "${options[@]}" | rofi -dmenu -p "Power" ;;
    bemenu) printf "%s\n" "${options[@]}" | bemenu -l 10 -p "Power" ;;
    dmenu) printf "%s\n" "${options[@]}" | dmenu -i -p "Power" ;;
  esac
}

confirm() {
  msg="$1"
  launcher=$(pick_launcher)
  if [ -z "$launcher" ]; then
    read -rp "$msg (y/N): " ans
    [[ "$ans" =~ ^[Yy] ]] && return 0 || return 1
  fi

  case "$launcher" in
    wofi) choice=$(printf "Yes\nNo\n" | wofi --show dmenu -p "$msg");;
    rofi) choice=$(printf "Yes\nNo\n" | rofi -dmenu -p "$msg");;
    bemenu) choice=$(printf "Yes\nNo\n" | bemenu -l 5 -p "$msg");;
    dmenu) choice=$(printf "Yes\nNo\n" | dmenu -p "$msg");;
  esac

  [[ "$choice" == "Yes" ]] && return 0 || return 1
}

do_logout() {
  # Try safe desktop/wayland-specific exits first (Hyprland / Sway), then systemd
  if command -v hyprctl >/dev/null 2>&1; then
    hyprctl dispatch exit
    return
  fi
  if command -v swaymsg >/dev/null 2>&1; then
    swaymsg exit
    return
  fi
  # If XDG_SESSION_ID is present, ask systemd to terminate the session
  if [ -n "${XDG_SESSION_ID:-}" ]; then
    loginctl terminate-session "$XDG_SESSION_ID" && return
  fi
  # Last-resort: kill user's graphical session (use with caution)
  pkill -KILL -u "$USER" || true
}

do_reboot() {
  systemctl reboot
}

do_poweroff() {
  systemctl poweroff
}

case "${1:-status}" in
  menu)
    choice=$(show_menu)
    case "$choice" in
      *Power*|*"Power off"*)
        if confirm "Power off?"; then
          do_poweroff
        fi
        ;;
      *Reboot*|*"Reboot"*)
        if confirm "Reboot?"; then
          do_reboot
        fi
        ;;
      *Logout*|*"Logout"*)
        if confirm "Logout?"; then
          do_logout
        fi
        ;;
      *)
        exit 0
        ;;
    esac
    ;;
  status)
    # simple icon for the bar; you can replace with username or uptime if you want
    echo ""
    ;;
  *)
    echo "Usage: $0 [menu|status]"
    exit 1
    ;;
esac

