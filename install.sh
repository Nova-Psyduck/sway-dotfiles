#!/usr/bin/env bash
# ==============================================================================
# SwayFX + QuickShell Dotfiles Installer (Multi-Distro & Idempotent)
# Supports: Arch Linux (and derivatives), Fedora, Debian/Ubuntu, openSUSE, Void
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"
TARGET_MODULES=("sway" "quickshell" "eww" "waybar" "foot" "rofi" "dunst" "gtklock")

LINK_MODE=""
INSTALL_DEPS=""
ENABLE_AUTO_SYNC=0
DRY_RUN=0

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Options:
  --symlink          Symlink configs from $DOTFILES_DIR/.config/ to $CONFIG_DIR/ (recommended)
  --copy             Copy configs instead of symlinking
  --no-deps          Skip package installation prompt
  --with-auto-sync   Install & enable systemd user watcher to auto-commit/push edits
  --dry-run          Print actions without modifying files
  -h, --help         Show this help message
EOF
}

for arg in "$@"; do
    case "$arg" in
        --symlink) LINK_MODE="1" ;;
        --copy) LINK_MODE="2" ;;
        --no-deps) INSTALL_DEPS="n" ;;
        --with-auto-sync) ENABLE_AUTO_SYNC=1 ;;
        --dry-run) DRY_RUN=1 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
    esac
done

run_cmd() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        echo "  [dry-run] $*"
    else
        "$@"
    fi
}

detect_distro() {
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        echo "${ID:-unknown}"
    else
        echo "unknown"
    fi
}

install_packages() {
    local distro="$1"
    case "$distro" in
        arch|cachyos|endeavouros|manjaro|garuda)
            local arch_pkgs=(
                sway waybar foot rofi-wayland dunst playerctl brightnessctl
                wireplumber pipewire-pulse grim slurp wl-clipboard
                ttf-iosevka-nerd noto-fonts noto-fonts-emoji python jq
                networkmanager bluez-utils imagemagick
            )
            local aur_pkgs=(swayfx quickshell-git eww waypaper clipmenu gtklock bluetui)
            echo "Installing Arch core packages via pacman..."
            run_cmd sudo pacman -S --needed "${arch_pkgs[@]}"
            local aur_helper=""
            if command -v yay &>/dev/null; then
                aur_helper="yay"
            elif command -v paru &>/dev/null; then
                aur_helper="paru"
            fi
            if [[ -n "$aur_helper" ]]; then
                echo "Installing AUR packages via $aur_helper..."
                run_cmd "$aur_helper" -S --needed "${aur_pkgs[@]}"
            else
                echo "⚠️  No AUR helper (yay/paru) found. Install manually: ${aur_pkgs[*]}"
            fi
            ;;
        fedora|nobara)
            local fedora_pkgs=(
                sway waybar foot rofi-wayland dunst playerctl brightnessctl
                wireplumber pipewire-utils grim slurp wl-clipboard
                google-noto-sans-fonts google-noto-emoji-fonts python3 jq
                NetworkManager bluez ImageMagick
            )
            echo "Installing Fedora packages via dnf..."
            run_cmd sudo dnf install -y "${fedora_pkgs[@]}"
            echo "ℹ️  Note: Install swayfx and quickshell from COPR or source (see README.md)."
            ;;
        ubuntu|debian|pop|linuxmint)
            local deb_pkgs=(
                sway waybar foot rofi dunst playerctl brightnessctl
                wireplumber pipewire-pulse grim slurp wl-clipboard
                fonts-noto fonts-noto-color-emoji python3 jq
                network-manager bluez imagemagick
            )
            echo "Installing Debian/Ubuntu packages via apt..."
            run_cmd sudo apt-get update
            run_cmd sudo apt-get install -y "${deb_pkgs[@]}"
            echo "ℹ️  Note: SwayFX and QuickShell require building from source or PPA (see README.md)."
            ;;
        opensuse*|tumbleweed)
            local suse_pkgs=(
                sway waybar foot rofi-wayland dunst playerctl brightnessctl
                wireplumber pipewire-pulseaudio grim slurp wl-clipboard
                noto-sans-fonts noto-coloremoji-fonts python3 jq
                NetworkManager bluez ImageMagick
            )
            echo "Installing openSUSE packages via zypper..."
            run_cmd sudo zypper install -y "${suse_pkgs[@]}"
            echo "ℹ️  Note: SwayFX and QuickShell may require OBS or building from source (see README.md)."
            ;;
        void)
            local void_pkgs=(
                sway Waybar foot rofi dunst playerctl brightnessctl
                wireplumber pipewire grim slurp wl-clipboard
                noto-fonts-ttf noto-fonts-emoji python3 jq
                NetworkManager bluez ImageMagick
            )
            echo "Installing Void Linux packages via xbps-install..."
            run_cmd sudo xbps-install -Sy "${void_pkgs[@]}"
            ;;
        *)
            echo "⚠️  Unrecognized distro ($distro). Please install dependencies manually (see README.md)."
            ;;
    esac
}

echo "────────────────────────────────────────────────────────────────"
echo "  🚀 SwayFX + QuickShell Dotfiles Installer"
echo "────────────────────────────────────────────────────────────────"
echo "Dotfiles Source : $DOTFILES_DIR"
echo "Target Config   : $CONFIG_DIR"
echo "Detected Distro : $(detect_distro)"
echo ""

# 1. Optional package installation
if [[ -z "$INSTALL_DEPS" ]]; then
    read -rp "Install core dependencies for $(detect_distro)? [y/N]: " INSTALL_DEPS
fi
if [[ "$INSTALL_DEPS" =~ ^[Yy]$ ]]; then
    install_packages "$(detect_distro)"
fi

# 2. Backup existing configs (skip modules already symlinked to this repo)
echo ""
echo "Checking existing configurations in $CONFIG_DIR..."
run_cmd mkdir -p "$CONFIG_DIR"
BACKED_UP=0

for mod in "${TARGET_MODULES[@]}"; do
    DEST="$CONFIG_DIR/$mod"
    SRC="$DOTFILES_DIR/.config/$mod"
    if [[ -L "$DEST" ]] && [[ "$(readlink -f "$DEST")" == "$(readlink -f "$SRC")" ]]; then
        echo "  ✓ $mod already symlinked to repo"
        continue
    fi
    if [[ -e "$DEST" || -L "$DEST" ]]; then
        run_cmd mkdir -p "$BACKUP_DIR"
        echo "  → Backing up existing $mod to $BACKUP_DIR/"
        run_cmd mv "$DEST" "$BACKUP_DIR/"
        BACKED_UP=1
    fi
done

if [[ $BACKED_UP -eq 1 ]]; then
    echo "✓ Existing configurations saved in $BACKUP_DIR"
fi

# 3. Link or copy modules
echo ""
if [[ -z "$LINK_MODE" ]]; then
    read -rp "Install mode? (1: Symlink [recommended, live-sync], 2: Copy) [1]: " LINK_MODE
    LINK_MODE=${LINK_MODE:-1}
fi

for mod in "${TARGET_MODULES[@]}"; do
    SRC="$DOTFILES_DIR/.config/$mod"
    DEST="$CONFIG_DIR/$mod"
    [[ -e "$SRC" ]] || continue

    if [[ -L "$DEST" ]] && [[ "$(readlink -f "$DEST")" == "$(readlink -f "$SRC")" ]]; then
        continue
    fi

    if [[ "$LINK_MODE" == "1" ]]; then
        run_cmd ln -sfn "$SRC" "$DEST"
        echo "  ✓ Symlinked $DEST -> $SRC"
    else
        run_cmd cp -r "$SRC" "$DEST"
        echo "  ✓ Copied $SRC -> $DEST"
    fi
done

# 4. Set executable permissions on scripts
echo ""
echo "Setting executable permissions on scripts..."
run_cmd chmod +x "$DOTFILES_DIR/.config/sway/lock.sh" 2>/dev/null || true
run_cmd chmod +x "$DOTFILES_DIR/.config/eww/scripts/"* 2>/dev/null || true
run_cmd chmod +x "$DOTFILES_DIR/.config/rofi/powermenu.sh" 2>/dev/null || true
run_cmd chmod +x "$DOTFILES_DIR/.config/dunst/"*.sh 2>/dev/null || true
run_cmd chmod +x "$DOTFILES_DIR/scripts/sync-dotfiles.sh" 2>/dev/null || true

# 5. Setup default wallpaper
run_cmd mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots"
if [[ -f "$DOTFILES_DIR/assets/wallpaper.png" && ! -f "$HOME/Pictures/Wallpapers/wallpaper.png" ]]; then
    run_cmd cp "$DOTFILES_DIR/assets/wallpaper.png" "$HOME/Pictures/Wallpapers/wallpaper.png"
    echo "✓ Default wallpaper copied to ~/Pictures/Wallpapers/wallpaper.png"
fi

# 6. Optional systemd user watcher for automatic Git commit & push
if [[ "$ENABLE_AUTO_SYNC" -eq 1 ]]; then
    SYSTEMD_USER_DIR="$CONFIG_DIR/systemd/user"
    run_cmd mkdir -p "$SYSTEMD_USER_DIR"
    run_cmd ln -sfn "$DOTFILES_DIR/systemd/sway-dotfiles-sync.path" "$SYSTEMD_USER_DIR/sway-dotfiles-sync.path"
    run_cmd ln -sfn "$DOTFILES_DIR/systemd/sway-dotfiles-sync.service" "$SYSTEMD_USER_DIR/sway-dotfiles-sync.service"
    if command -v systemctl &>/dev/null; then
        run_cmd systemctl --user daemon-reload
        run_cmd systemctl --user enable --now sway-dotfiles-sync.path
        echo "✓ Enabled systemd user watcher (sway-dotfiles-sync.path)"
    fi
fi

echo ""
echo "────────────────────────────────────────────────────────────────"
echo "  🎉 Installation Complete!"
echo "────────────────────────────────────────────────────────────────"
echo "• Start SwayFX: run 'sway' from a TTY (or select Sway in your DM)"
echo "• Core Shortcuts (\$mod = Super):"
echo "    \$mod + Return   : Foot terminal"
echo "    \$mod + d        : Rofi launcher"
echo "    \$mod + l        : QuickShell lockscreen"
echo "    \$mod + t        : Toggle Eww dashboard"
echo "    \$mod + Shift+e  : Power menu"
echo "    \$mod + Shift+c  : Reload SwayFX config"
echo "• Manual Git sync:  $DOTFILES_DIR/scripts/sync-dotfiles.sh"
echo "────────────────────────────────────────────────────────────────"
