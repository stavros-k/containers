#!/usr/bin/env bash
# Ghostty, the terminal: its package, from the Ghostty COPR (not in Fedora's
# repos), and a shortcut on the kiosk desktop. Its files (files/, copied over
# the image): its config, and what makes it the terminal: for apps that ask for
# one (/etc/xdg/xdg-terminals.list, read by xdg-terminal-exec, Fedora's) and
# for MATE's own launchers (dconf, 50-kiosk-terminal). Run at build time (see
# Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

# the COPR, for this install only
cp /tmp/app/ghostty.repo /etc/yum.repos.d/
dnf_install ghostty xdg-terminal-exec
rm /etc/yum.repos.d/ghostty.repo

desktop_shortcut /usr/share/applications/com.mitchellh.ghostty.desktop
