#!/usr/bin/env bash
# The info panel on the kiosk desktop (like Windows' BGInfo): hostname, network
# addresses, image version, health. Conky, from Fedora, draws it. Its files:
#   usr/share/kiosk/desktop-info.conf  the panel: window, sections
#   usr/libexec/kiosk/desktop-info     the sections' text: values, colours
#   …/.config/autostart/desktop-info.desktop  starts it at login (enforced)
# Run at build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh

# glxinfo and xrandr: the panel's graphics section; pactl (pulseaudio-utils):
# its audio section (see desktop-info)
dnf_install conky glx-utils xrandr pulseaudio-utils
