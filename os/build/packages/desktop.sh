#!/usr/bin/env bash
# Packages for the desktop: display manager, Plasma on X11, network, audio.
# GPU drivers come before it (drivers.sh), the apps (browser, file manager,
# terminal) after it (apps.sh), each their own layer.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh

pkgs=(
  sddm                  # display manager
  plasma-desktop        # Plasma shell + settings (pulls plasma-workspace, kwin)
  plasma-workspace-x11  # the Plasma (X11) session + startplasma-x11
  plasma-nm             # network/Wi-Fi applet + settings (KDE NetworkManager UI)
  xorg-x11-server-Xorg  # the X server
  NetworkManager-wifi   # Wi-Fi backend for NetworkManager (pulls wpa_supplicant)
  unclutter-xfixes      # hides the mouse cursor on inactivity/touch (X11)
  openssh-server        # remote access

  # Audio and Bluetooth: the kiosk apps play sound. Plasma only recommends
  # these, so they're listed to stay installed whatever happens to weak deps.
  pipewire              # audio server
  pipewire-pulseaudio   # PulseAudio compatibility, what most apps talk to
  wireplumber           # PipeWire's session manager (routes devices to apps)
  plasma-pa             # Plasma's volume control
  bluez                 # Bluetooth
)

dnf_install "${pkgs[@]}"
