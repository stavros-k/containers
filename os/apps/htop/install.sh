#!/usr/bin/env bash
# htop, the process viewer, and a shortcut on the kiosk desktop. Its launcher
# runs it in a terminal (Terminal=true), which Xfce opens in Ghostty. Run at
# build time (see Containerfile).
set -euxo pipefail
# shellcheck source=../../build/lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../../build/lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

dnf_install htop
desktop_shortcut /usr/share/applications/htop.desktop
