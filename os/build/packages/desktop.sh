#!/usr/bin/env bash
# Packages for the desktop: display manager, Xfce on X11, network, audio.
# GPU drivers come before it (drivers.sh), the apps (browser, terminal) after
# it (build/programs/, apps/), each their own layer.
#
# X11, not Wayland: the RMM's remote desktop (MeshCentral in Tactical RMM,
# RMMZit) only works on X11. Xfce is X11-first.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

pkgs=(
  # Display manager: autologins the kiosk user (/etc/sddm.conf.d/kiosk.conf).
  sddm
  sddm-x11                    # SDDM on X11; pulls the X server (xorg-x11-server-Xorg)

  # Xfce, the parts we use rather than the whole xfce-desktop group (which
  # brings an installer, update notifier, VPN plugins and more). Config:
  # /etc/xdg/xfce4/xfconf/xfce-perchannel-xml/.
  xfce4-session               # the session (/usr/share/xsessions/xfce.desktop)
  xfwm4                       # window manager and compositor
  greybird-xfwm4-theme        # its dark window borders (xfwm4.xml)
  xfce4-panel                 # panels
  xfce4-whiskermenu-plugin    # searchable app menu on the panel (xfce4-panel.xml)
  xfdesktop                   # wallpaper and desktop icons (ours: build/configure/wallpaper.sh)
  xfce4-settings              # settings dialogs and the settings daemon
  # No xfce4-power-manager: display, power keys and sleep are set once, at
  # system level (xorg.conf.d, logind.conf.d, sleep.conf.d); it would set them
  # a second time.
  # No notification daemon (xfce4-notifyd): no popups over what's on screen.
  # Apps' notifications go nowhere.
  greybird-dark-theme         # dark GTK theme (xsettings.xml)
  Thunar                      # file manager
  dbus-tools                  # dbus-send: Thunar's Preferences entry (thunar-settings) is
                              # a script that asks Thunar over D-Bus to open the dialog
  xfce-polkit                 # password prompts for admin actions
  unclutter-xfixes            # hides an idle mouse cursor (~/.config/autostart/unclutter.desktop)

  # Network
  NetworkManager-wifi         # Wi-Fi backend for NetworkManager (pulls wpa_supplicant)
  network-manager-applet      # network/Wi-Fi tray icon and settings
  openssh-server              # remote access
  # Boot health: rolls a failed update back. Checks: ours
  # (/usr/lib/greenboot/check/required.d/50-kiosk.sh) and the default set's
  # watchdog check; its config: /etc/greenboot/greenboot.conf.
  greenboot
  greenboot-default-health-checks

  # Audio and Bluetooth: the kiosk apps play sound.
  pipewire                    # audio server
  pipewire-pulseaudio         # PulseAudio compatibility, what most apps talk to
  wireplumber                 # PipeWire's session manager (routes devices to apps)
  xfce4-pulseaudio-plugin     # volume control on the panel
  pavucontrol                 # the full volume mixer it opens
  bluez                       # Bluetooth
  blueman                     # Bluetooth tray icon and settings
)

dnf_install "${pkgs[@]}"

# "Display": resolution and monitors (xfce4-settings)
desktop_shortcut /usr/share/applications/xfce-display-settings.desktop
