# Hyprland External Monitor Setup

Automatic external monitor management for Hyprland on Asahi Linux (Apple Silicon).

## Features

- ✅ Automatic lid close/open detection
- ✅ HDMI hotplug (plug and play)
- ✅ Automatic workspace redistribution
- ✅ Proper scaling and positioning
- ✅ Manual controls as backup

## Quick Install

```bash
# Clone the repo
git clone https://github.com/YOUR-USERNAME/hyprland-external-monitor.git
cd hyprland-external-monitor

# Run the install script
chmod +x install.sh
./install.sh
```

## Manual Setup

### 1. Copy Scripts

```bash
cp scripts/hyprland-workspace-manager.sh ~/.local/bin/
cp scripts/hyprland-monitor-watcher.sh ~/.local/bin/
chmod +x ~/.local/bin/hyprland-workspace-manager.sh
chmod +x ~/.local/bin/hyprland-monitor-watcher.sh
```

### 2. Find Your Device Names

**Monitor names:**
```bash
hyprctl monitors
```

**Lid switch name (on Asahi: "Apple SMC power/lid events"):**
```bash
hyprctl devices -j | jq -r '.switches[] | .name'
```

### 3. Configure Your Setup

Edit `config/monitors.conf` with your monitor names, resolutions, and positions:

```conf
# External monitor (top)
monitor = HDMI-A-1, 1920x1080@144, 0x0, 1.2

# Laptop screen (bottom)
monitor = eDP-1, 3024x1890@60, 0x900, 2
```

Edit `config/bindings.conf` - replace the device name if different:

```conf
bindl = , switch:on:Apple SMC power/lid events, exec, ~/.local/bin/hyprland-workspace-manager.sh lid-close
bindl = , switch:off:Apple SMC power/lid events, exec, ~/.local/bin/hyprland-workspace-manager.sh lid-open
```

### 4. Add to Hyprland Config

Append configs to your Hyprland setup:

```bash
cat config/monitors.conf >> ~/.config/hypr/monitors.conf
cat config/bindings.conf >> ~/.config/hypr/bindings.conf
cat config/autostart.conf >> ~/.config/hypr/autostart.conf
```

### 5. Update Scripts with Your Monitor Names

Edit both scripts and replace monitor names:
- Change `HDMI-A-1` to your external monitor name
- Change `eDP-1` to your laptop screen name

### 6. Reload and Start

```bash
hyprctl reload
~/.local/bin/hyprland-monitor-watcher.sh &
```

## How It Works

**Lid closed + HDMI:**
- Laptop screen off
- All workspaces → external monitor

**Lid open + HDMI:**
- Both screens on
- Odd workspaces (1,3,5,7,9) → laptop
- Even workspaces (2,4,6,8,10) → external

**HDMI unplug:**
- All workspaces → laptop

**HDMI plug:**
- Workspaces redistribute automatically

## Manual Controls

- `SUPER + L` - Lid close mode
- `SUPER + U` - Lid open mode

## Troubleshooting

**Lid not detected?**

Test with this in `bindings.conf`:
```conf
bindl = , switch:on:YOUR-DEVICE-NAME, exec, notify-send "Lid" "Closed!"
```

Close lid - if you see notification, it works!

**Workspaces stuck?**

```bash
# Manually fix
~/.local/bin/hyprland-workspace-manager.sh lid-close
# or
~/.local/bin/hyprland-workspace-manager.sh lid-open
```

**Monitor names changed?**

Update monitor names in both scripts:
- `~/.local/bin/hyprland-workspace-manager.sh`
- `~/.local/bin/hyprland-monitor-watcher.sh`

## Customization

- **Change workspace distribution:** Edit the `move_odd_workspaces` and `move_even_workspaces` functions
- **Monitor check interval:** Change `sleep 2` in monitor watcher
- **Different positioning:** Adjust coordinates in monitors.conf

## Requirements

- Hyprland
- jq (for JSON parsing)
- Asahi Linux (for Apple SMC lid detection)

Install dependencies:
```bash
sudo pacman -S jq
```

## Contributing

Pull requests welcome! If you have improvements or support for other hardware, please contribute.

## License

MIT

---

For the Hyprland + Asahi Linux community
