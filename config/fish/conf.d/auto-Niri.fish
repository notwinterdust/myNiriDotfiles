# Auto start Niri on tty1
if status is-login; and status is-interactive; and not set -q __NIRI_AUTOSTARTED; and test -z "$DISPLAY" -a -z "$WAYLAND_DISPLAY" -a "$XDG_VTNR" = "1"
    set -gx __NIRI_AUTOSTARTED 1
    mkdir -p ~/.cache
    exec niri-session > ~/.cache/niri.log 2>&1
end
