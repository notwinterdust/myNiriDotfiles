#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────────────────
# dot-files-niri — Minimal Arch Linux -> Full Niri + iNiR (NiHiL) Installer
# ─────────────────────────────────────────────────────────────────────────────

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INIR_SRC_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/inir-src"
INIR_STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/user"
NOCONFIRM=""
if [[ "${1:-}" == "--noconfirm" || "${1:-}" == "-y" || "${1:-}" == "--yes" ]]; then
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

# ── Install iNiR shell + Niri + Quickshell + NiHiL family ───────────────────
info "Fetching iNiR (Niri + Quickshell shell)..."
mkdir -p "$(dirname "$INIR_SRC_DIR")"
if [[ -d "$INIR_SRC_DIR/.git" ]]; then
    git -C "$INIR_SRC_DIR" pull --ff-only || warn "Could not fast-forward $INIR_SRC_DIR; using existing checkout."
else
    rm -rf "$INIR_SRC_DIR"
    git clone https://github.com/snowarch/inir.git "$INIR_SRC_DIR"
fi

info "Running iNiR installer (dependencies, Quickshell, Niri, SDDM, and families)..."
if ! (
    cd "$INIR_SRC_DIR"
    INIR_INSTALL_SDDM_THEME=yes \
    INIR_INSTALL_WALLS=no \
    INIR_INSTALL_YAMIS=yes \
    ./setup install -y --compositor niri --set-default-shell
); then
    warn "iNiR setup exited with a warning/error; verifying core components..."
fi

INIR_BIN="${XDG_BIN_HOME:-$HOME/.local/bin}/inir"
if [[ ! -x "$INIR_BIN" ]] && command -v inir >/dev/null 2>&1; then
    INIR_BIN="$(command -v inir)"
fi

for cmd in qs niri; do
    command -v "$cmd" >/dev/null 2>&1 || error "Required binary '$cmd' was not installed by iNiR setup."
done
[[ -x "$INIR_BIN" ]] || error "Required launcher '$INIR_BIN' was not installed by iNiR setup."

if [[ ! -d "$HOME/.config/quickshell/inir/modules/nihil" ]]; then
    info "Installing NiHiL family from iNiR Hub..."
    "$INIR_BIN" hub sync || true
    "$INIR_BIN" hub install --accept-reach nihil || warn "Could not install nihil from hub; run: inir hub install nihil"
fi

if [[ -d "$HOME/.config/quickshell/inir/modules/nihil/settings" ]] && command -v python3 >/dev/null 2>&1; then
    info "Hiding other theme families from NiHiL Settings..."
    python3 "$REPO_DIR/scripts/patch-nihil-settings.py" "$HOME/.config/quickshell/inir/modules/nihil/settings" || true
fi

# ── Extra apps & tools from these dotfiles ──────────────────────────────────
EXTRA_PACKAGES=(
    btop
    fastfetch
    neovim
    ripgrep
    fd
    fzf
    firefox
    inter-font
    ttf-jetbrains-mono-nerd
    bluez
    bluez-utils
    blueman
    networkmanager
    network-manager-applet
    nm-connection-editor
)

info "Installing extra desktop packages..."
sudo pacman -S --needed $NOCONFIRM "${EXTRA_PACKAGES[@]}"

# ── Enable core system services ─────────────────────────────────────────────
info "Enabling system services..."
sudo systemctl enable --now NetworkManager || true
sudo systemctl enable --now bluetooth || true
sudo systemctl enable --now power-profiles-daemon || true

# ── Deploy wallpapers ───────────────────────────────────────────────────────
mkdir -p "$HOME/Pictures/Wallpapers" "$HOME/Pictures/Screenshots" "$HOME/Videos/Recordings"
cp -n "$REPO_DIR/wallpapers/"* "$HOME/Pictures/Wallpapers/" 2>/dev/null || true

# ── Deploy personal dotfiles & NiHiL configuration ──────────────────────────
BACKUP_DIR="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"

prepare_copy_dir() {
    local dst="$1"
    if [[ -L "$dst" ]]; then
        rm -f "$dst"
    elif [[ -e "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$dst" "$BACKUP_DIR/"
    fi
    mkdir -p "$dst"
}

backup_file_if_real() {
    local dst="$1"
    if [[ -L "$dst" ]]; then
        rm -f "$dst"
    elif [[ -e "$dst" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -a "$dst" "$BACKUP_DIR/"
    fi
}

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

info "Applying iNiR NiHiL config and personal dotfiles..."

# Copy iNiR config.json (expanded for current $HOME so Settings UI can write to it)
prepare_copy_dir "$HOME/.config/inir"
backup_file_if_real "$HOME/.config/inir/config.json"
sed "s|__HOME__|$HOME|g" "$REPO_DIR/config/inir/config.json" > "$HOME/.config/inir/config.json"

# Mark first-run complete so the iNiR welcome/setup wizard never launches
mkdir -p "$INIR_STATE_DIR"
touch "$INIR_STATE_DIR/first_run.txt"

# Copy Niri config (expanded for current $HOME; remove old symlink first if present)
prepare_copy_dir "$HOME/.config/niri"
mkdir -p "$HOME/.config/niri/config.d"
backup_file_if_real "$HOME/.config/niri/config.kdl"
cp -f "$REPO_DIR/config/niri/config.kdl" "$HOME/.config/niri/config.kdl"
for f in "$REPO_DIR"/config/niri/config.d/*.kdl; do
    dst_kdl="$HOME/.config/niri/config.d/$(basename "$f")"
    rm -f "$dst_kdl"
    sed "s|__HOME__|$HOME|g" "$f" > "$dst_kdl"
done

# Copy Kitty, GTK, and Fish configs (iNiR / color generation writes into these dirs)
for dir in kitty gtk-3.0 gtk-4.0 fish; do
    if [[ -d "$REPO_DIR/config/$dir" ]]; then
        prepare_copy_dir "$HOME/.config/$dir"
        rm -rf "${HOME:?}/.config/$dir"
        mkdir -p "$HOME/.config/$dir"
        cp -a "$REPO_DIR/config/$dir/." "$HOME/.config/$dir/"
    fi
done

# Link static app configs (including Neovim)
for item in btop cava fastfetch nvim starship.toml; do
    if [[ -e "$REPO_DIR/config/$item" ]]; then
        link_item "$REPO_DIR/config/$item" "$HOME/.config/$item"
    fi
done

# Bootstrap LazyVim plugins headlessly so Neovim is ready immediately
if command -v nvim >/dev/null 2>&1; then
    info "Syncing Neovim (LazyVim) plugins..."
    nvim --headless "+Lazy! restore" +qa || warn "Neovim plugin sync skipped/incomplete; plugins will install on first launch."
fi

# ── Apply wallpaper & theme colors ──────────────────────────────────────────
DEFAULT_WP="$HOME/Pictures/Wallpapers/wallhaven-8gr6go.png"
ACCEL_BIN="$HOME/.config/quickshell/inir/scripts/lib/accel-run"
if [[ -f "$DEFAULT_WP" && -x "$ACCEL_BIN" ]]; then
    info "Generating iNiR theme colors from default wallpaper..."
    mkdir -p "$INIR_STATE_DIR/generated"
    "$ACCEL_BIN" material-colors \
        --path "$DEFAULT_WP" --mode dark \
        --termscheme "$HOME/.config/quickshell/inir/defaults/colors/terminal/scheme-base.json" --blend_bg_fg \
        --json-output "$INIR_STATE_DIR/generated/colors.json" \
        --palette-output "$INIR_STATE_DIR/generated/palette.json" \
        --terminal-output "$INIR_STATE_DIR/generated/terminal.json" \
        --meta-output "$INIR_STATE_DIR/generated/theme-meta.json" \
        --render-templates "$HOME/.config/matugen" \
        > "$INIR_STATE_DIR/generated/material_colors.scss" 2>/dev/null || true
    "$ACCEL_BIN" applycolor-native "$HOME/.config/quickshell/inir/defaults/colors" 2>/dev/null || true
fi

# Set GTK / Qt monochrome icon theme & dark preference
if command -v gsettings >/dev/null 2>&1; then
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface icon-theme 'yet-another-monochrome-icon-set' 2>/dev/null || true
    gsettings set org.gnome.desktop.interface cursor-theme 'breeze_cursors' 2>/dev/null || true
fi
if [[ -x "$ACCEL_BIN" ]]; then
    "$ACCEL_BIN" ini-set "$HOME/.config/kdeglobals" Icons Theme "yet-another-monochrome-icon-set" 2>/dev/null || true
    "$ACCEL_BIN" ini-set "$HOME/.config/qt5ct/qt5ct.conf" Appearance icon_theme "yet-another-monochrome-icon-set" 2>/dev/null || true
    "$ACCEL_BIN" ini-set "$HOME/.config/qt6ct/qt6ct.conf" Appearance icon_theme "yet-another-monochrome-icon-set" 2>/dev/null || true
fi

# Set fish as default shell
if command -v fish >/dev/null 2>&1 && [[ "${SHELL:-}" != */fish ]]; then
    info "Setting fish as default shell..."
    chsh -s "$(command -v fish)" || warn "Could not change default shell automatically; run: chsh -s /usr/bin/fish"
fi

# Restart iNiR if already running in the current session
if systemctl --user is-active inir.service >/dev/null 2>&1; then
    info "Restarting running iNiR session..."
    systemctl --user restart inir.service || true
fi

info "Installation complete! Reboot to log into Niri + iNiR (NiHiL)."
