#!/usr/bin/env bash
# Monitor watcher for Hyprland - detects HDMI connection/disconnection
# and automatically manages workspaces

EXTERNAL_MONITOR="HDMI-A-1"
LAST_STATE=""

# Function to check if external monitor is connected
is_external_connected() {
    hyprctl monitors -j | jq -e ".[] | select(.name == \"$EXTERNAL_MONITOR\")" > /dev/null 2>&1
}

# Initial state
if is_external_connected; then
    LAST_STATE="connected"
else
    LAST_STATE="disconnected"
fi

# Monitor for changes
while true; do
    sleep 2  # Check every 2 seconds

    if is_external_connected; then
        CURRENT_STATE="connected"
    else
        CURRENT_STATE="disconnected"
    fi

    # Detect state change
    if [[ "$CURRENT_STATE" != "$LAST_STATE" ]]; then
        if [[ "$CURRENT_STATE" == "connected" ]]; then
            echo "External monitor connected"
            ~/.local/bin/hyprland-workspace-manager.sh hdmi-connect
        else
            echo "External monitor disconnected"
            ~/.local/bin/hyprland-workspace-manager.sh hdmi-disconnect
        fi
        LAST_STATE="$CURRENT_STATE"
    fi
done
