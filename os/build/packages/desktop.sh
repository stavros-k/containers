#!/usr/bin/env bash
# Packages for the desktop: display manager, MATE on X11, network, audio.
# GPU drivers come before it (drivers.sh), the apps (browser, terminal) after
# it (apps/), each their own layer.
#
# X11, not Wayland: the RMM's remote desktop (MeshCentral in Tactical RMM,
# RMMZit) and Splashtop's only work on X11. MATE is X11 only.
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

pkgs=(
  # Display manager: autologins the kiosk user (/etc/sddm.conf.d/kiosk.conf).
  sddm
  sddm-x11                    # SDDM on X11; pulls the X server (xorg-x11-server-Xorg)

  # MATE, the parts we use rather than the whole mate-desktop group (which
  # brings a screensaver, power manager, notification popups and more; see
  # dnf_excludes in build/lib/dnf.sh). Its settings: dconf,
  # /etc/dconf/db/local.d/ (build/configure/dconf.sh).
  mate-session-manager        # the session (/usr/share/xsessions/mate.desktop)
  marco                       # window manager and compositor
  mate-panel                  # the panel, its menu, window list, tray and clock
  mate-settings-daemon        # applies the settings (theme, fonts, displays, keys)
  mate-control-center         # settings dialogs (Appearance, Displays, ...)
  mate-themes                 # the dark theme, GTK and window borders (BlackMATE)
  caja                        # file manager, and the desktop (wallpaper and icons)
  mate-polkit                 # password prompts for admin actions
  # No mate-power-manager: display, power keys and sleep are set once, at
  # system level (xorg.conf.d, logind.conf.d, sleep.conf.d); it would set them
  # a second time. No notification daemon (mate-notification-daemon): no popups
  # over what's on screen. Apps' notifications go nowhere.

  # Network
  NetworkManager-wifi         # Wi-Fi backend for NetworkManager (pulls wpa_supplicant)
  network-manager-applet      # network/Wi-Fi tray icon and settings

  # Audio and Bluetooth: the kiosk apps play sound.
  pipewire                    # audio server
  pipewire-pulseaudio         # PulseAudio compatibility, what most apps talk to
  wireplumber                 # PipeWire's session manager (routes devices to apps)
  mate-media                  # volume control on the panel, and the Sound settings
  bluez                       # Bluetooth
  blueman                     # Bluetooth tray icon and settings
)

dnf_install "${pkgs[@]}"

# "Displays": resolution and monitors (mate-control-center)
desktop_shortcut /usr/share/applications/mate-display-properties.desktop
