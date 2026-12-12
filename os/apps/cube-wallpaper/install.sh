#!/usr/bin/env bash
# Our wallpaper (files/usr/share/backgrounds/desktop.png) as the desktop's
# default, on every monitor. Run at build time, in the cube stage (see
# Containerfile).
#
# The desktop's wallpaper setting (locked, rootfs/…/dconf/db/local.d/
# 50-kiosk-look) names Fedora's own wallpaper,
# /usr/share/backgrounds/images/default.jxl (from desktop-backgrounds-compat),
# so the base image stays neutral; here, that path becomes ours. The .jxl name
# is only the path: the image loader goes by the content, a PNG here.
#
# Made here rather than kept as a symlink in git, which Windows checkouts turn
# into a plain text file.
set -euxo pipefail

fallback=/usr/share/backgrounds/images/default.jxl
ours=/usr/share/backgrounds/desktop.png

# Fail rather than quietly do nothing if Fedora ever moves the fallback.
test -e "$fallback"
test -f "$ours"
ln -sfr "$ours" "$fallback"
