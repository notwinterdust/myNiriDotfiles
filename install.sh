#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# dot-files-niri — Minimal Arch Linux -> Full Niri Desktop Installer
# ─────────────────────────────────────────────────────────────────────────────

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NOCONFIRM=""
if [[ "${1:-}" == "--noconfirm" ]]; then
    NOCONFIRM="--noconfirm"
fi

info()  { printf '\033[1;34m[INFO]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[WARN]\033[0m %s\n' "$*"; }
error() { printf '\033[1;31m[ERR ]\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "$EUID" -eq 0 ]]; then
    error "Do not run install.sh as root. Run as your normal user (sudo will be used when needed)."
fi

if [[ ! -f /etc/arch-release ]]; then
    error "This installer targets Arch Linux (or Arch-based distros like CachyOS / EndeavourOS)."
fi

info "Updating system and installing base prerequisites..."
sudo pacman -Syu --needed $NOCONFIRM base-devel git curl wget unzip jq

# Ensure an AUR helper is installed
AUR_HELPER=""
if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"
elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"
else
    info "Installing yay (AUR helper)..."
    rm -rf /tmp/yay-bin
    git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
    (cd /tmp/yay-bin && makepkg -si --needed $NOCONFIRM)
    rm -rf /tmp/yay-bin
    AUR_HELPER="yay"
fi

REPO_PACKAGES=(
    # Niri & Wayland portals / auth
    niri
    xwayland-satellite
    xdg-desktop-portal-gnome
    xdg-desktop-portal-gtk
    polkit-kde-agent
    qt5-wayland
    qt6-wayland

    # Desktop shell equivalents (Waybar, Fuzzel, SwayNC, Swaylock, Wlogout, Wallpaper, Theming)
    waybar
    fuzzel
    swaync
    swaylock
    awww
    matugen
    wlsunset

    # Screenshots, OCR, Recording, Clipboard, Media & Brightness
    grim
    slurp
    swappy
    wf-recorder
    tesseract
    tesseract-data-eng
    wl-clipboard
    cliphist
    brightnessctl
    playerctl
    libnotify

    # Audio, Network, Bluetooth, Power
    pipewire
    pipewire-pulse
    pipewire-alsa
    wireplumber
    networkmanager
    network-manager-applet
    nm-connection-editor
    bluez
    bluez-utils
    blueman
    power-profiles-daemon
    pavucontrol

    # GTK / Qt Theming, Icons, Cursors & Fonts
    adw-gtk-theme
    papirus-icon-theme
    capitaine-cursors
    breeze-cursors
    qt5ct
    qt6ct
    ttf-jetbrains-mono-nerd
    inter-font
    noto-fonts
    noto-fonts-emoji

    # Terminal, Shell & Apps
    kitty
    fish
    starship
    eza
    btop
    cava
    fastfetch
    neovim
    ripgrep
    fd
    fzf
    nautilus
    gvfs
    gvfs-mtp
    file-roller
    nwg-look
    nwg-displays
    firefox
)

info "Installing official repository packages..."
sudo pacman -S --needed $NOCONFIRM "${REPO_PACKAGES[@]}"

AUR_PACKAGES=(
    wlogout
    eww
    darkly-bin
    ttf-gabarito-git
    ttf-google-sans
)

info "Installing AUR packages via $AUR_HELPER..."
for pkg in "${AUR_PACKAGES[@]}"; do
    $AUR_HELPER -S --needed $NOCONFIRM "$pkg" || warn "Optional AUR package '$pkg' failed to install; continuing."
done

info "Enabling system services..."
sudo systemctl enable --now NetworkManager || true
sudo systemctl enable --now bluetooth || true
sudo systemctl enable --now power-profiles-daemon || true

# ── Deploy configs ──────────────────────────────────────────────────────────
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
link_item() {
    local src="$1"
    local dst="$2"
    mkdir -p "$(dirname "$dst")"
    if [[ -e "$dst" && ! -L "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        mv "$dst" "$BACKUP_DIR/"
        warn "Backed up existing $dst -> $BACKUP_DIR/"
    fi
    ln -sfn "$src" "$dst"
}

info "Linking configuration files..."
for dir in "$REPO_DIR"/config/*; do
    name="$(basename "$dir")"
    link_item "$dir" "$HOME/.config/$name"
done

link_item "$REPO_DIR/local/share/color-schemes/iNiR-qtct.conf" "$HOME/.local/share/color-schemes/iNiR-qtct.conf"

mkdir -p "$HOME/.local/bin"
for bin in "$REPO_DIR"/local/bin/*; do
    name="$(basename "$bin")"
    chmod +x "$bin"
    link_item "$bin" "$HOME/.local/bin/$name"
done

mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings"
cp -n "$REPO_DIR/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true

# ── Apply initial Material You theme ────────────────────────────────────────
DEFAULT_WP="$HOME/Pictures/Wallpapers/wallhaven-8gr6go.png"
if [[ -f "$DEFAULT_WP" ]]; then
    mkdir -p "$HOME/.cache"
    printf '%s\n' "$DEFAULT_WP" > "$HOME/.cache/current-wallpaper"
    if command -v matugen >/dev/null 2>&1; then
        info "Generating Material You theme from default wallpaper..."
        matugen image "$DEFAULT_WP" || warn "matugen failed; using bundled static theme colors."
    fi
fi

# Set GTK dark preference
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme 'capitaine-cursors-light' 2>/dev/null || true
fi

# Set fish as default shell
if command -v fish >/dev/null 2>&1 && [[ "${SHELL:-}" != */fish ]]; then
    info "Setting fish as default shell..."
    chsh -s "$(command -v fish)" || warn "Could not change default shell automatically; run: chsh -s /usr/bin/fish"
fi

info "Installation complete! Reboot or log in on TTY1 to start Niri automatically."
