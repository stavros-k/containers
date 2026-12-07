#!/usr/bin/env bash
# Ghostty, the terminal: its package, from the Ghostty COPR (not in Fedora's
# repos), and a shortcut on the kiosk desktop. Its files (files/, copied over
# the image): its config, and the Xfce helper that lets Xfce start it as the
# terminal. Set as the terminal, and on the panel, by the desktop's own config
# (helpers.rc, xfce4-panel.xml). Run at build time (see Containerfile).
set -euxo pipefail
# shellcheck source=../../build/lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../../build/lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

# the COPR, for this install only
cp /tmp/apps/ghostty/ghostty.repo /etc/yum.repos.d/
dnf_install ghostty
rm /etc/yum.repos.d/ghostty.repo

desktop_shortcut /usr/share/applications/com.mitchellh.ghostty.desktop
