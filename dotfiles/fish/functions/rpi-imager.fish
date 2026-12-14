function rpi-imager --description 'Run Raspberry Pi Imager with the elevation it requires'
    # Imager 2.x refuses to run unprivileged. sudo drops WAYLAND_DISPLAY and
    # keeps DISPLAY, which sends Qt to Xwayland where root has no auth cookie,
    # so pass the Wayland session through explicitly instead.
    sudo env WAYLAND_DISPLAY=$WAYLAND_DISPLAY XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR QT_QPA_PLATFORM=wayland /usr/bin/rpi-imager $argv
end
