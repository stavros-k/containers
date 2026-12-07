#!/usr/bin/env bash
# htop, the process viewer, and a shortcut on the kiosk desktop. Its launcher
# runs it in a terminal (Terminal=true), which Xfce opens in Ghostty. Run at
# build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

dnf_install htop
desktop_shortcut /usr/share/applications/htop.desktop
