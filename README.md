<div align="center">

# 🌌 SwayFX + QuickShell Dotfiles

**A cohesive, Wayland-native desktop rice built on SwayFX, QuickShell (custom status bar & Caelestia-inspired lockscreen), Eww, Foot, Rofi, and Dunst.**

[![Window Manager](https://img.shields.io/badge/WM-SwayFX-7aa2f7?style=for-the-badge&logo=wayland&logoColor=white)](https://github.com/WillPower3309/swayfx)
[![Shell](https://img.shields.io/badge/Shell-QuickShell-b4befe?style=for-the-badge&logo=qt&logoColor=11111b)](https://quickshell.outfoxxed.me/)
[![Distros](https://img.shields.io/badge/Linux-Arch%20%7C%20Fedora%20%7C%20Debian%2FUbuntu%20%7C%20openSUSE%20%7C%20Void-a6e3a1?style=for-the-badge&logo=linux&logoColor=11111b)](#-multi-distro-installation)
[![License](https://img.shields.io/badge/License-MIT-f9e2af?style=for-the-badge)](#-license)

</div>

---

## 📑 Table of Contents

- [✨ What's Included](#-whats-included)
- [📸 Showcase](#-showcase)
- [🚀 Quick Start](#-quick-start)
- [🐧 Multi-Distro Installation](#-multi-distro-installation)
  - [Required Fonts](#required-fonts)
  - [Arch Linux & Derivatives](#arch-linux--derivatives)
  - [Fedora](#fedora)
  - [Debian / Ubuntu](#debian--ubuntu)
  - [openSUSE Tumbleweed](#opensuse-tumbleweed)
  - [Void Linux](#void-linux)
- [🔄 Live Sync & Auto-Backup System](#-live-sync--auto-backup-system)
- [⌨️ Keybindings Reference](#️-keybindings-reference)
- [🧩 Architecture & Customization](#-architecture--customization)
- [💻 New Laptop / Fresh OS Migration Checklist](#-new-laptop--fresh-os-migration-checklist)
- [🛠 Troubleshooting](#-troubleshooting)
- [📁 Repository Structure](#-repository-structure)

---

## ✨ What's Included

| Component | Tool | Highlights |
|:---|:---|:---|
| **Compositor** | [SwayFX](https://github.com/WillPower3309/swayfx) / [Sway](https://github.com/swaywm/sway) | `14px` rounded corners, 3-pass Gaussian blur (`blur_radius 8`), soft drop shadows, `10px` inner / `3px` outer gaps, autotiling |
| **Status Bar** | [QuickShell](https://quickshell.outfoxxed.me/) (`~/.config/quickshell/bar/`) | Sway workspace pills, focused window title, MPRIS media pill, CPU/RAM/Temp/Disk/Uptime telemetry, Wi-Fi (`nmcli`), Bluetooth (`bluetui` + `bluetoothctl` + battery %), UPower battery, Dunst notification badge, clock pill, and AC plug/unplug sound alerts |
| **Lockscreen** | [QuickShell](https://quickshell.outfoxxed.me/) (`~/.config/quickshell/lock.qml`) | `WlSessionLock` + PAM authentication (`LockContext.qml`), Caelestia-inspired dark palette (`#0b0d13` / `#b4befe`), live clock, system gauges, weather (`wttr.in`), MPRIS media card, and notifications summary; fallback to `gtklock` via `lock.sh` |
| **Dashboard** | [Eww](https://github.com/elkowar/eww) | Responsive 1-, 2-, and 4-column hardware & media dashboard (`$mod + t`) powered by Sway IPC |
| **Terminal** | [Foot](https://codeberg.org/dnkl/foot) | Fast Wayland terminal with custom dark themes (`siduck.ini`, `catppuccin.ini`, `bark.ini`) |
| **Launcher & Menus** | [Rofi](https://github.com/davatorium/rofi) | Wayland app launcher (`$mod + d`) and power menu (`$mod + Shift + e`) |
| **Notifications** | [Dunst](https://github.com/dunst-project/dunst) | Minimal notification daemon + volume/brightness OSD scripts |
| **Legacy Bar** | [Waybar](https://github.com/Alexays/Waybar) | Included with 20+ alternate bar presets under `.config/waybar/styles/` |

---

## 📸 Showcase

### Clean Desktop & QuickShell Dynamic Island Bar
![Clean Desktop](assets/screenshots/desktop_clean.png)

| QuickShell Bar — Page 1 (Media, Workspaces & Status) | QuickShell Bar — Page 2 (Bluetooth & Live Telemetry) |
|:---:|:---:|
| ![QuickShell Bar Page 1](assets/screenshots/quickshell_bar_page1.png) | ![QuickShell Bar Page 2](assets/screenshots/quickshell_bar_page2.png) |

| Tiling Workflow (`btop` + `yazi` + `foot`) | Rofi App Launcher |
|:---:|:---:|
| ![Tiling Workflow](assets/screenshots/tiling_workflow.png) | ![Rofi Launcher](assets/screenshots/launcher_rofi.png) |

| Eww System & Media Dashboard | QuickShell Lockscreen (`WlSessionLock`) |
|:---:|:---:|
| ![Eww Dashboard](assets/screenshots/dashboard_eww.png) | ![QuickShell Lockscreen](assets/screenshots/lockscreen_quickshell.png) |

| Centered Floating Terminal |
|:---:|
| ![Floating Window](assets/screenshots/floating_showcase.png) |

<details>
<summary><b>Responsive Eww Dashboard Layouts (Vertical, 2-Column Wide & 4-Column Banner)</b></summary>

| Vertical Mode | 2-Column Split Mode |
|:---:|:---:|
| ![Vertical Mode](assets/screenshots/dash_vertical2.png) | ![Wide Mode](assets/screenshots/dash_wide_680.png) |

![Horizontal Mode](assets/screenshots/dash_horizontal_final.png)

</details>

---

## 🚀 Quick Start

Clone the repository and run the automated, idempotent installer:

```bash
git clone https://github.com/Nova-Psyduck/sway-dotfiles.git ~/sway-dotfiles
cd ~/sway-dotfiles
./install.sh
```

Useful installer flags:
```bash
./install.sh --symlink --with-auto-sync   # Symlink configs + enable auto GitHub sync
./install.sh --symlink --no-deps          # Only symlink configs (skip package manager)
./install.sh --dry-run                    # Preview every action without changing files
```

The installer automatically:
1. Detects your Linux distribution (`/etc/os-release`) and offers to install core packages.
2. Backs up any pre-existing `~/.config/<module>` directories to `~/.config_backup_<timestamp>/` (skipping modules already symlinked to this repo).
3. Symlinks `.config/*` into `~/.config/` so edits are live in both places.
4. Marks all helper scripts executable and sets up `~/Pictures/Wallpapers/wallpaper.png`.

---

## 🐧 Multi-Distro Installation

While `install.sh` handles package installation automatically where supported, here are the exact dependencies for any Linux distribution.

### Required Fonts

The QuickShell bar, lockscreen, and Sway config expect:
- **Iosevka Nerd Font** (`Bar.qml`, `sway/config`)
- **Inter** & **Inter Display** (`LockSurface.qml`, `ClockWidget.qml`)
- **CaskaydiaCove Nerd Font** (`MediaCard.qml`, `GaugesCard.qml`)
- **Noto Sans** & **Noto Color Emoji**

> On non-Arch distros, you can install Nerd Fonts from [nerdfonts.com](https://www.nerdfonts.com/font-downloads) into `~/.local/share/fonts/` and run `fc-cache -fv`.

### Arch Linux & Derivatives

```bash
# Core packages
sudo pacman -S --needed \
  sway waybar foot rofi-wayland dunst playerctl brightnessctl \
  wireplumber pipewire-pulse grim slurp wl-clipboard \
  ttf-iosevka-nerd noto-fonts noto-fonts-emoji python jq \
  networkmanager bluez-utils imagemagick

# AUR packages (via yay or paru)
yay -S --needed swayfx quickshell-git eww waypaper clipmenu gtklock bluetui
```

### Fedora

```bash
sudo dnf install -y \
  sway waybar foot rofi-wayland dunst playerctl brightnessctl \
  wireplumber pipewire-utils grim slurp wl-clipboard \
  google-noto-sans-fonts google-noto-emoji-fonts python3 jq \
  NetworkManager bluez ImageMagick
```
- **SwayFX & QuickShell on Fedora**: Install via COPR (e.g. `swayfx` / `quickshell` community COPRs) or build from source ([SwayFX](https://github.com/WillPower3309/swayfx), [QuickShell](https://quickshell.outfoxxed.me/docs/v0.1.0/guide/install/)).

### Debian / Ubuntu

```bash
sudo apt-get update && sudo apt-get install -y \
  sway waybar foot rofi dunst playerctl brightnessctl \
  wireplumber pipewire-pulse grim slurp wl-clipboard \
  fonts-noto fonts-noto-color-emoji python3 jq \
  network-manager bluez imagemagick
```
- **SwayFX & QuickShell on Debian/Ubuntu**: Build from source using `meson`/`ninja` (SwayFX) and `cmake`/`qt6` (QuickShell). Standard `sway` works out of the box if you comment out the `sway-visuals` block at the bottom of `.config/sway/config`.

### openSUSE Tumbleweed

```bash
sudo zypper install -y \
  sway waybar foot rofi-wayland dunst playerctl brightnessctl \
  wireplumber pipewire-pulseaudio grim slurp wl-clipboard \
  noto-sans-fonts noto-coloremoji-fonts python3 jq \
  NetworkManager bluez ImageMagick
```

### Void Linux

```bash
sudo xbps-install -Sy \
  sway Waybar foot rofi dunst playerctl brightnessctl \
  wireplumber pipewire grim slurp wl-clipboard \
  noto-fonts-ttf noto-fonts-emoji python3 jq \
  NetworkManager bluez ImageMagick
```

> [!TIP]
> **Using standard Sway instead of SwayFX?**
> Comment out the `# sway-visuals` section (`corner_radius`, `shadows`, `blur`) at the bottom of `~/.config/sway/config` and everything else will run identically.

---

## 🔄 Live Sync & Auto-Backup System

This repository is designed so `~/.config/sway` and `~/.config/quickshell` are **symlinked** directly to `~/sway-dotfiles/.config/sway` and `~/sway-dotfiles/.config/quickshell`:

```
~/.config/sway        ──▶  ~/sway-dotfiles/.config/sway
~/.config/quickshell  ──▶  ~/sway-dotfiles/.config/quickshell
```

- **Instant local sync**: Editing `~/.config/sway/config` or any `.qml` file immediately updates the tracked file inside `~/sway-dotfiles/`—there is only one physical file.
- **One-command GitHub sync**:
  ```bash
  ~/sway-dotfiles/scripts/sync-dotfiles.sh
  ```
  (Pass `--no-push` to commit locally without pushing.)
- **Optional automatic Git commit & push on save (`systemd --user`)**:
  Enable the included path watcher (`systemd/sway-dotfiles-sync.path`) so any edit to your Sway config or QuickShell bar/lockscreen automatically commits and pushes to GitHub after a 2-second debounce:
  ```bash
  ./install.sh --symlink --no-deps --with-auto-sync
  # Check watcher status anytime:
  systemctl --user status sway-dotfiles-sync.path
  ```

---

## ⌨️ Keybindings Reference

Default `$mod` is `Super` (Windows key).

### Window & Workspace Management

| Keybinding | Action |
|:---|:---|
| `$mod + Return` | Open **Foot** terminal |
| `$mod + p` / `$mod + b` | Open **Kitty** / **Alacritty** |
| `$mod + q` | Close focused window |
| `$mod + d` | Open **Rofi** app launcher |
| `$mod + t` | Toggle **Eww** dashboard |
| `$mod + l` | Lock screen with **QuickShell** (`lock.qml`) |
| `$mod + Escape` | System mode: `(l)` lock, `(r)` reboot, `(p)` poweroff |
| `$mod + Shift + e` | Open **Rofi** power menu |
| `$mod + f` | Toggle fullscreen |
| `$mod + Shift + Space` | Toggle floating (`900x600`, centered) |
| `$mod + h` / `$mod + v` | Split horizontal / vertical |
| `$mod + s` / `$mod + w` / `$mod + e` | Stacking / tabbed / toggle split layout |
| `$mod + j` / `k` / `;` (or Arrow keys) | Move focus |
| `$mod + Shift + j` / `k` / `l` / `;` | Move focused window |
| `$mod + 1..0` | Switch to workspace `1`–`10` |
| `$mod + Shift + 1..0` | Move container to workspace `1`–`10` |
| `$mod + r` | Enter resize mode |
| `$mod + Shift + c` | Reload SwayFX configuration |

### Media, Screenshots & Utilities

| Keybinding | Action |
|:---|:---|
| `XF86AudioRaiseVolume` / `LowerVolume` / `Mute` | Volume control with Dunst OSD |
| `XF86MonBrightnessUp` / `Down` | Display brightness control with Dunst OSD |
| `$mod + Shift + s` | Area screenshot (`grim` + `slurp` -> `~/Pictures/Screenshots/` & `wl-copy`) |
| `$mod + c` | Clipboard history (`clipmenu` + `fzf`) |
| `$mod + Shift + p` | Wayland color picker (`hyprpicker -a`) |
| `$mod + i` | Dismiss active Dunst notification |
| `$mod + n` | Toggle night light (`redshift-toggle`) |
| `$mod + Shift + b` | Launch Brave browser |

---

## 🧩 Architecture & Customization

### QuickShell Bar & Lockscreen (`~/.config/quickshell/`)
- **`shell.qml`**: Main QuickShell daemon spawned by Sway (`exec_always ... quickshell`). Instantiates `Bar {}` across all `Quickshell.screens`, listens to `UPower.onBatteryChanged` for AC plug/unplug audio cues (`pw-play`), and exposes a `lock` IPC handler (`quickshell ipc call lock lock`).
- **`lock.qml`**: Standalone `WlSessionLock` entry point triggered by `$mod + l` (`quickshell -p ~/.config/quickshell/lock.qml`).
- **`bar/Theme.qml` & `Theme.qml`**: Centralized color tokens (`#0b0d13`, `#b4befe`, `#89b4fa`, `#a6e3a1`) and font families. Edit these two files to re-theme the entire bar and lockscreen.
- **Hot-reloading QuickShell**: Reload Sway (`$mod + Shift + c`) or run `pkill -x quickshell; quickshell &`.

### SwayFX Aesthetics (`.config/sway/config`)
- **Gaps & Borders**: `gaps inner 10`, `gaps outer 3`, `default_border none`.
- **Effects**: `corner_radius 14`, `shadows enable`, `blur enable` (`blur_passes 3`, `blur_radius 8`).

---

## 💻 New Laptop / Fresh OS Migration Checklist

When setting up a new machine or distro:
1. **Run the installer**: `git clone https://github.com/Nova-Psyduck/sway-dotfiles.git ~/sway-dotfiles && cd ~/sway-dotfiles && ./install.sh`
2. **Check monitor names**: Run `swaymsg -t get_outputs` and update `output eDP-1 ...`, `output HDMI-A-1 ...`, and `workspace ... output ...` in `~/.config/sway/config`.
3. **Verify wallpaper**: Run `waypaper` once to select/restore your wallpaper (`waypaper --restore` runs at startup).
4. **Verify fonts**: Run `fc-list | grep -iE "Iosevka|Inter|Caskaydia"` to confirm all UI fonts are available.
5. **Enable auto-sync (optional)**: `systemctl --user enable --now sway-dotfiles-sync.path` (make sure your Git SSH key or credential helper is configured for `git push`).

---

## 🛠 Troubleshooting

- **QuickShell bar doesn't appear**: Run `quickshell` manually in a terminal to see QML/module errors. Ensure Qt6 Wayland, `quickshell`, `jq`, and `swaymsg` are installed.
- **Lockscreen password fails**: QuickShell's `LockContext.qml` uses `Quickshell.Services.Pam`. Ensure your distro's PAM service allows `quickshell` (or use the fallback `~/.config/sway/lock.sh` with `gtklock`).
- **Missing icons (`□`) in bar or lockscreen**: Install `Iosevka Nerd Font` and `CaskaydiaCove Nerd Font`, then run `fc-cache -fv`.
- **SwayFX errors on startup**: If running standard `sway` instead of `swayfx`, comment out the `corner_radius`, `shadows`, and `blur` lines at the bottom of `~/.config/sway/config`.

---

## 📁 Repository Structure

```
sway-dotfiles/
├── .config/
│   ├── sway/              # SwayFX config & fallback lock.sh
│   ├── quickshell/        # QuickShell bar (bar/*) & Caelestia-style lockscreen (lock.qml)
│   ├── eww/               # Responsive Eww dashboard, SCSS & Sway IPC scripts
│   ├── waybar/            # Waybar configs & 20+ style presets
│   ├── foot/              # Foot terminal config & themes
│   ├── rofi/              # App launcher & power menu
│   ├── dunst/             # Notification daemon & volume/brightness HUD scripts
│   └── gtklock/           # Fallback Wayland lockscreen theme
├── scripts/
│   └── sync-dotfiles.sh   # Safe Git commit & push helper
├── systemd/
│   ├── sway-dotfiles-sync.path
│   └── sway-dotfiles-sync.service
├── assets/
│   ├── wallpaper.png
│   └── screenshots/
├── install.sh             # Multi-distro, idempotent installer
└── README.md
```

---

## 📜 License

MIT License — free to use, modify, and share.
