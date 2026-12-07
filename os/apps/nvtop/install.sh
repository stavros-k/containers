#!/usr/bin/env bash
# nvtop, a GPU usage viewer (Intel, AMD and NVIDIA; like htop, for the GPU),
# and a shortcut on the kiosk desktop. Its launcher runs it in a terminal
# (Terminal=true), which Xfce opens in Ghostty. Run at build time (see
# Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

dnf_install nvtop
desktop_shortcut /usr/share/applications/nvtop.desktop
