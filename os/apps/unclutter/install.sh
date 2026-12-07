#!/usr/bin/env bash
# unclutter, which hides the mouse pointer when it's idle or on a touch tap:
# its package (unclutter-xfixes), from Fedora. Started at login, with its
# settings, by files/…/.config/autostart/unclutter.desktop (enforced). Run at
# build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh

dnf_install unclutter-xfixes
