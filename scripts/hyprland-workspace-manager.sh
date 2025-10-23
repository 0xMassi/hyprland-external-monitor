#!/usr/bin/env bash
# Hyprland workspace manager for multi-monitor setups
# Automatically moves workspaces between monitors based on lid state and monitor availability

LID_STATE_FILE="/tmp/hyprland-lid-state"

# Function to check if a monitor is active
is_monitor_active() {
    local monitor="$1"
    hyprctl monitors -j | jq -e ".[] | select(.name == \"$monitor\" and .disabled == false)" > /dev/null 2>&1
}

# Function to check if lid is closed
is_lid_closed() {
    [[ -f "$LID_STATE_FILE" ]] && [[ "$(cat "$LID_STATE_FILE")" == "closed" ]]
}

# Function to move all odd workspaces (1,3,5,7,9) to a target monitor
move_odd_workspaces() {
    local target_monitor="$1"
    for ws in 1 3 5 7 9; do
        hyprctl dispatch moveworkspacetomonitor "$ws" "$target_monitor" 2>/dev/null
    done
}

# Function to move all even workspaces (2,4,6,8,10) to a target monitor
move_even_workspaces() {
    local target_monitor="$1"
    for ws in 2 4 6 8 10; do
        hyprctl dispatch moveworkspacetomonitor "$ws" "$target_monitor" 2>/dev/null
    done
}

case "$1" in
    lid-close)
        # When lid closes, move all laptop workspaces to external monitor
        echo "closed" > "$LID_STATE_FILE"
        if is_monitor_active "HDMI-A-1"; then
            move_odd_workspaces "HDMI-A-1"
            sleep 0.1
            hyprctl keyword monitor "eDP-1, disable"
        fi
        ;;

    lid-open)
        # When lid opens, re-enable laptop screen and restore workspace positions
        echo "open" > "$LID_STATE_FILE"
        hyprctl keyword monitor "eDP-1, 3024x1890@60, 0x900, 2"
        hyprctl keyword monitor "HDMI-A-1, 1920x1080@144, 0x0, 1.2"
        sleep 0.2

        # If external monitor is still connected, redistribute workspaces
        if is_monitor_active "HDMI-A-1"; then
            move_odd_workspaces "eDP-1"
        fi
        ;;

    hdmi-disconnect)
        # When HDMI disconnects, move all external workspaces to laptop
        if is_monitor_active "eDP-1"; then
            move_even_workspaces "eDP-1"
        fi
        ;;

    hdmi-connect)
        # When HDMI connects, redistribute workspaces
        sleep 0.5  # Give time for monitor to initialize

        # If lid is closed, disable laptop screen and move all workspaces to HDMI
        if is_lid_closed; then
            move_odd_workspaces "HDMI-A-1"
            move_even_workspaces "HDMI-A-1"
            hyprctl keyword monitor "eDP-1, disable"
        elif is_monitor_active "eDP-1" && is_monitor_active "HDMI-A-1"; then
            # Both monitors active (lid open), redistribute workspaces
            move_even_workspaces "HDMI-A-1"
        elif is_monitor_active "HDMI-A-1"; then
            # Only HDMI active, move all workspaces to it
            move_odd_workspaces "HDMI-A-1"
            move_even_workspaces "HDMI-A-1"
        fi
        ;;

    *)
        echo "Usage: $0 {lid-close|lid-open|hdmi-disconnect|hdmi-connect}"
        exit 1
        ;;
esac
