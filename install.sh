#!/usr/bin/env bash
# ==============================================================================
# Sway Dotfiles Installer
# Replicates the Sway + Eww + Waybar + Foot + Rofi Rice
# ==============================================================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"
TARGET_MODULES=("sway" "eww" "waybar" "foot" "rofi" "dunst" "gtklock")

# Dependencies for Arch Linux
ARCH_PKGS=(
    sway
    waybar
    foot
    rofi-wayland
    dunst
    playerctl
    brightnessctl
    wireplumber
    pipewire-pulse
    grim
    slurp
    wl-clipboard
    ttf-iosevka-nerd
    noto-fonts
    noto-fonts-emoji
    python
    jq
)

# Optional AUR packages (e.g. swayfx, eww, waypaper)
AUR_PKGS=(
    eww
    swayfx
    waypaper
    clipmenu
)

echo "──────────────────────────────────────────────────────"
echo "  🚀 Sway Dotfiles Installer                          "
echo "──────────────────────────────────────────────────────"
echo "Dotfiles Source : $DOTFILES_DIR"
echo "Target Config   : $CONFIG_DIR"
echo ""

# 1. Option to install package dependencies
if command -v pacman &>/dev/null; then
    read -rp "Install required packages via pacman/yay now? [y/N]: " INSTALL_DEPS
    if [[ "$INSTALL_DEPS" =~ ^[Yy]$ ]]; then
        echo "Installing core dependencies..."
        sudo pacman -S --needed "${ARCH_PKGS[@]}"

        # Check for AUR helper
        AUR_HELPER=""
        if command -v yay &>/dev/null; then
            AUR_HELPER="yay"
        elif command -v paru &>/dev/null; then
            AUR_HELPER="paru"
        fi

        if [[ -n "$AUR_HELPER" ]]; then
            echo "Installing AUR dependencies ($AUR_HELPER)..."
            $AUR_HELPER -S --needed "${AUR_PKGS[@]}"
        else
            echo "⚠️  No AUR helper (yay/paru) found. Please manually install: ${AUR_PKGS[*]}"
        fi
    fi
fi

# 2. Backup existing configs if they exist
echo ""
echo "Checking existing configurations in $CONFIG_DIR..."
mkdir -p "$CONFIG_DIR"
BACKED_UP=0

for mod in "${TARGET_MODULES[@]}"; do
    if [[ -d "$CONFIG_DIR/$mod" || -f "$CONFIG_DIR/$mod" ]]; then
        mkdir -p "$BACKUP_DIR"
        echo "  → Backing up existing $mod to $BACKUP_DIR/"
        mv "$CONFIG_DIR/$mod" "$BACKUP_DIR/"
        BACKED_UP=1
    fi
done

if [[ $BACKED_UP -eq 1 ]]; then
    echo "✓ Existing configurations saved in $BACKUP_DIR"
fi

# 3. Choose link mode (symlink or copy)
echo ""
read -rp "How would you like to install the configs? (1: Symlink [recommended], 2: Copy) [1]: " LINK_MODE
LINK_MODE=${LINK_MODE:-1}

for mod in "${TARGET_MODULES[@]}"; do
    SRC="$DOTFILES_DIR/.config/$mod"
    DEST="$CONFIG_DIR/$mod"
    if [[ -e "$SRC" ]]; then
        if [[ "$LINK_MODE" == "1" ]]; then
            ln -sf "$SRC" "$DEST"
            echo "  ✓ Symlinked $mod -> $DEST"
        else
            cp -r "$SRC" "$DEST"
            echo "  ✓ Copied $mod -> $DEST"
        fi
    fi
done

# 4. Set execution permissions on scripts
echo ""
echo "Setting executable permissions on scripts..."
chmod +x "$DOTFILES_DIR/.config/eww/scripts/"* 2>/dev/null || true
chmod +x "$DOTFILES_DIR/.config/sway/lock.sh" 2>/dev/null || true
chmod +x "$DOTFILES_DIR/.config/rofi/powermenu.sh" 2>/dev/null || true
chmod +x "$DOTFILES_DIR/.config/dunst/"*.sh 2>/dev/null || true

# 5. Setup default wallpaper
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Projects/Berserk"
if [[ -f "$DOTFILES_DIR/assets/wallpaper.png" ]]; then
    cp "$DOTFILES_DIR/assets/wallpaper.png" "$HOME/Pictures/Wallpapers/wallpaper.png"
    cp "$DOTFILES_DIR/assets/wallpaper.png" "$HOME/Projects/Berserk/wallhaven-jed8yq.png"
    cp "$DOTFILES_DIR/assets/wallpaper.png" "$HOME/Projects/Berserk/wallhaven-gw1mxd.png"
    echo "✓ Default wallpaper copied to ~/Pictures/Wallpapers and ~/Projects/Berserk"
fi

echo ""
echo "──────────────────────────────────────────────────────"
echo "  🎉 Installation Complete!                           "
echo "──────────────────────────────────────────────────────"
echo "• Launch Sway: type 'sway' from a TTY"
echo "• In Sway:"
echo "    $mod+Return  : Open Foot terminal"
echo "    $mod+d       : Open Rofi application launcher"
echo "    $mod+t       : Toggle responsive Eww Dashboard"
echo "    $mod+Shift+e : Open Power Menu"
echo "    $mod+Shift+c : Reload Sway config"
echo "• To reload Eww styles anytime: 'eww reload'"
echo "──────────────────────────────────────────────────────"
