# 🌌 Sway Dotfiles

A sleek, minimal, and fully responsive **Sway / SwayFX** desktop setup featuring an adaptive **Eww dashboard**, custom **Waybar**, **Foot** terminal, **Rofi** launcher, and **Dunst** notifications.

---

## 📸 Preview Showcase

| Responsive Eww Dashboard (Vertical) | 2-Column Split Mode (Wide) |
|:---:|:---:|
| ![Vertical Mode](assets/screenshots/dash_vertical2.png) | ![Wide Mode](assets/screenshots/dash_wide_680.png) |

<br/>

### 4-Column Horizontal Banner Layout
*When resizing into a wide or banner window, all 4 cards dynamically adjust side-by-side in a single row without any scrolling:*
![Horizontal Mode](assets/screenshots/dash_horizontal_final.png)

---

## ⚡ Features & Components

- **Window Manager**: [SwayFX](https://github.com/WillPower3309/swayfx) / [Sway](https://github.com/swaywm/sway) with native blur, corner radius, and dual-monitor support.
- **Interactive Dashboard**: [Eww](https://github.com/elkowar/eww) (ElKowar's Wacky Widgets) with real-time hardware gauges, live media player, volume & brightness scales, and instant responsive layouts via Sway IPC.
- **Top Status Bar**: [Waybar](https://github.com/Alexays/Waybar) with workspace indicators, media metadata, network, battery, and clock.
- **Terminal Emulator**: [Foot](https://codeberg.org/dnkl/foot) with custom minimalist themes.
- **Application Launcher & Menus**: [Rofi](https://github.com/davatorium/rofi) (`rofi-wayland`) for app launching (`$mod+d`) and power management (`$mod+Shift+e`).
- **Notifications**: [Dunst](https://github.com/dunst-project/dunst) paired with custom volume and brightness HUD scripts.
- **Lockscreen**: Custom [Swaylock](https://github.com/swaywm/swaylock) & [gtklock](https://github.com/jovanlanik/gtklock) integration with dynamic music metadata and wallpaper blur.

---

## 📦 Requirements & Dependencies

### Arch Linux (Core Packages)

```bash
sudo pacman -S --needed \
    sway \
    waybar \
    foot \
    rofi-wayland \
    dunst \
    playerctl \
    brightnessctl \
    wireplumber \
    pipewire-pulse \
    grim \
    slurp \
    wl-clipboard \
    ttf-iosevka-nerd \
    noto-fonts \
    noto-fonts-emoji \
    python \
    jq
```

### AUR Packages (Recommended for SwayFX & Eww)

```bash
yay -S --needed \
    swayfx \
    eww \
    waypaper \
    clipmenu \
    gtklock
```

> [!NOTE]
> SwayFX provides smooth window corner rounding and background blur. If you are using standard Sway, the configuration is 100% compatible out of the box.

---

## 🚀 Quick Start (Automated Installation)

Clone the repository and run the interactive setup script:

```bash
git clone https://github.com/Nova-Psyduck/sway-dotfiles.git ~/sway-dotfiles
cd ~/sway-dotfiles
./install.sh
```

The script will:
1. Offer to install all required dependencies (via `pacman` and `yay`/`paru`).
2. Automatically backup any existing configs to `~/.config_backup_<timestamp>/`.
3. Symlink all modules cleanly to `~/.config/`.
4. Ensure all helper scripts have executable permissions.
5. Copy the default wallpaper into `~/Pictures/Wallpapers/`.

---

## 🛠 Manual Installation (GNU Stow or Symlink)

If you prefer manual installation using GNU Stow:

```bash
git clone https://github.com/Nova-Psyduck/sway-dotfiles.git ~/sway-dotfiles
cd ~/sway-dotfiles
stow -t ~ .
```

Or copy directly:
```bash
cp -r .config/* ~/.config/
chmod +x ~/.config/eww/scripts/* ~/.config/sway/lock.sh ~/.config/rofi/powermenu.sh ~/.config/dunst/*.sh
```

---

## ⌨️ Keybindings Reference

Default `$mod` key is `Super` (Windows key).

### Core Navigation & Windows

| Keybinding | Action |
|:---|:---|
| `$mod + Return` | Open Foot terminal |
| `$mod + q` | Close focused window |
| `$mod + d` | Open Rofi application launcher |
| `$mod + t` | Toggle responsive Eww Dashboard |
| `$mod + Shift + e` | Open Rofi Power Menu (Shutdown, Reboot, Lock) |
| `$mod + f` | Toggle window fullscreen |
| `$mod + Shift + Space` | Toggle floating mode (centered 900x600) |
| `$mod + h` / `$mod + v` | Split horizontally / vertically |
| `$mod + j` / `k` / `l` / `;` | Focus left / down / up / right |
| `$mod + Shift + j` / `k` / `l` / `;` | Move container left / down / up / right |
| `$mod + 1` - `0` | Switch to workspace 1–10 |
| `$mod + Shift + 1` - `0` | Move container to workspace 1–10 |
| `$mod + Shift + c` | Reload Sway configuration |

### System & Media Controls

| Keybinding | Action |
|:---|:---|
| `XF86AudioRaiseVolume` | Increase volume (+5%) with Dunst HUD |
| `XF86AudioLowerVolume` | Decrease volume (-5%) with Dunst HUD |
| `XF86AudioMute` | Mute / Unmute audio |
| `XF86MonBrightnessUp` | Increase display brightness (+5%) |
| `XF86MonBrightnessDown` | Decrease display brightness (-5%) |
| `$mod + Shift + s` | Screenshot area selection (copied to clipboard & saved) |
| `$mod + c` | Open clipboard history (`clipmenu`) |
| `$mod + Shift + p` | Color picker (`hyprpicker`) |

---

## 🎛 Customization Guide

### 1. Eww Dashboard Layout & Responsiveness
The dashboard at `~/.config/eww/` automatically detects window resizing in realtime through the Sway IPC listener (`scripts/layout`):
- **Vertical Single Column**: Active when width $< 520\text{px}$.
- **2-Column Grid**: Active when $520\text{px} \le \text{width} < 880\text{px}$.
- **4-Column Horizontal Banner**: Active when width $\ge 880\text{px}$ or wide landscape aspect ratio.
- **Compact Scaling**: Automatically applied when vertical space is tight.

To customize dashboard colors and rounding, edit `~/.config/eww/eww.scss`:
```scss
$bg:        #090c15;
$surface:   #13161c;
$card:      #181c24;
$gold:      #E0B875;
$blue:      #7aa2f7;

$radius-window: 16px;   // Dashboard outer corner radius
$radius-card:   12px;   // Inner card radius
```
Reload changes immediately with:
```bash
eww reload
```

### 2. Display Outputs & Scaling
Edit `~/.config/sway/config` to match your display monitors:
```sway
# Laptop display (Scaled 1.6x)
output eDP-1 pos 0 85 scale 1.6

# External HDMI monitor
output HDMI-A-1 pos 1400 0 res 1920x1080@120Hz
```

### 3. Setting Wallpapers
Use `waypaper` GUI or reload using `swww`:
```bash
waypaper
# Or restore on boot:
waypaper --restore
```

---

## 📁 Repository Structure

```
sway-dotfiles/
├── .config/
│   ├── sway/          # Sway & SwayFX configuration + lock screen script
│   ├── eww/           # Responsive dashboard, SCSS styles, and pollers
│   ├── waybar/        # Top status bar configs & CSS modules
│   ├── foot/          # Foot terminal config & color themes
│   ├── rofi/          # App launcher & power menu styling
│   ├── dunst/         # Notification daemon & HUD scripts
│   └── gtklock/       # Wayland lock screen layout & theme
├── assets/
│   ├── wallpaper.png  # Default wallpaper
│   └── screenshots/   # Showcase preview images
├── install.sh         # Interactive automated installer
└── README.md          # Complete documentation
```

---

## 📜 License
MIT License. Free to use, modify, and distribute.
