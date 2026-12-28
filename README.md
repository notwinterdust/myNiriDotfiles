# dot-files-niri

Standalone, **iNiR-free** Niri desktop dotfiles replicating the exact layout, keybinds, animations, and Material You / dark glassy aesthetic using standard Wayland tools.

## What's Included (iNiR -> Standalone Equivalents)

| Component | Standalone Tool |
|---|---|
| Compositor | `niri` + `xwayland-satellite` |
| Status Bar | `waybar` |
| App Launcher & Clipboard | `fuzzel` + `cliphist` + `wl-clipboard` |
| Notifications | `swaync` |
| Lock Screen | `swaylock` |
| Power Menu | `wlogout` (with `fuzzel` fallback) |
| Wallpaper & Dynamic Theme | `awww` + `matugen` |
| Desktop Clock Widget | `conky` (Wayland transparent clock) |
| Screenshots & OCR | `grim` + `slurp` + `swappy` + `tesseract` |
| Screen Recording | `wf-recorder` |
| Terminal & Shell | `kitty` + `fish` + `starship` + `eza` |
| Editor | `neovim` (LazyVim + glassy transparent theme) |
| GTK / Qt Theming | `adw-gtk-theme` + `Darkly` (`qt5ct`/`qt6ct`) + `Papirus-Dark` + `capitaine-cursors` |
| Apps | `firefox`, `nautilus`, `btop`, `cava`, `fastfetch`, `pavucontrol`, `blueman`, `nm-connection-editor` |

## Installation (from a minimal Arch Linux install)

```bash
git clone <your-repo-url> ~/dot-files-niri
cd ~/dot-files-niri
./install.sh
```

Use `./install.sh --noconfirm` for unattended installation.

## Keybinds

> **Note:** Keyboard layout is set to `fr` (AZERTY) in `config/niri/config.d/10-input-and-cursor.kdl`, and workspace/column binds in `70-binds.kdl` match AZERTY. Change `layout "fr"` and workspace keys if you use QWERTY.

- `Mod+Space`: App launcher (`fuzzel`)
- `Mod+,`: Settings menu (Displays, GTK/Qt, Audio, Network, Shortcuts, Config)
- `Mod+!`: Keyboard shortcuts cheatsheet (`show-hotkey-overlay`)
- `Mod+T` / `Mod+Return`: Terminal (`kitty`)
- `Super+W`: Browser (`firefox`)
- `Super+E`: File manager (`nautilus`)
- `Mod+V`: Clipboard history (`cliphist` + `fuzzel`)
- `Mod+N`: Notification center (`swaync`)
- `Ctrl+Alt+T`: Wallpaper picker + automatic Material You re-theme (`wallpaper-picker`)
- `Mod+Shift+S` / `Ctrl+Shift+S`: Region screenshot & annotate (`grim` + `slurp` + `swappy`)
- `Mod+Shift+X`: OCR region to clipboard (`screenshot-ocr`)
- `Mod+Shift+R`: Toggle region recording (`record-region`)
- `Mod+Alt+L`: Lock screen (`swaylock`)
- `Mod+Shift+Q`: Power menu (`wlogout`)
- `Mod+Tab`: Niri overview
- `Mod+Q`: Close window
