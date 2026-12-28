# Auto start Niri on tty1
if status is-login; and test -z "$DISPLAY" -a -z "$WAYLAND_DISPLAY" -a "$XDG_VTNR" = "1"
    mkdir -p ~/.cache
    exec niri-session > ~/.cache/niri.log 2>&1
end
