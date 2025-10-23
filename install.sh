#!/usr/bin/env bash

echo "=== Hyprland External Monitor Setup Installer ==="
echo ""

# Check dependencies
if ! command -v jq &> /dev/null; then
    echo "Error: jq is not installed"
    echo "Install with: sudo pacman -S jq"
    exit 1
fi

# Copy scripts
echo "Installing scripts..."
mkdir -p ~/.local/bin
cp scripts/hyprland-workspace-manager.sh ~/.local/bin/
cp scripts/hyprland-monitor-watcher.sh ~/.local/bin/
chmod +x ~/.local/bin/hyprland-workspace-manager.sh
chmod +x ~/.local/bin/hyprland-monitor-watcher.sh
echo "✓ Scripts installed"

# Detect monitors
echo ""
echo "Detecting your monitors..."
hyprctl monitors | grep -E "Monitor|^[[:space:]]+[0-9]+x[0-9]+" | head -6

# Detect lid switch
echo ""
echo "Detecting lid switch..."
LID_SWITCH=$(hyprctl devices -j | jq -r '.switches[] | .name')
if [[ -n "$LID_SWITCH" ]]; then
    echo "✓ Found: $LID_SWITCH"
else
    echo "⚠ No lid switch detected"
fi

echo ""
echo "=== Configuration Required ==="
echo ""
echo "Before completing setup, you need to:"
echo ""
echo "1. Edit config files with YOUR monitor names and resolutions:"
echo "   - config/monitors.conf"
echo "   - Update HDMI-A-1 and eDP-1 to your actual monitor names"
echo "   - Update resolutions and positions"
echo ""
echo "2. Edit scripts with YOUR monitor names:"
echo "   - ~/.local/bin/hyprland-workspace-manager.sh"
echo "   - ~/.local/bin/hyprland-monitor-watcher.sh"
echo ""
echo "3. Check lid switch device name in config/bindings.conf"
echo "   Current detected: $LID_SWITCH"
echo ""
echo "After editing configs, run:"
echo "  cat config/monitors.conf >> ~/.config/hypr/monitors.conf"
echo "  cat config/bindings.conf >> ~/.config/hypr/bindings.conf"
echo "  cat config/autostart.conf >> ~/.config/hypr/autostart.conf"
echo "  hyprctl reload"
echo ""
echo "See README.md for detailed instructions"
