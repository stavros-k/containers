#!/usr/bin/env bash
# Our wallpaper (files/usr/share/backgrounds/desktop.png) as the desktop's
# default, on every monitor. Run at build time, in the cube stage (see
# Containerfile).
#
# Xfce's desktop (xfdesktop) shows a fixed fallback file wherever no wallpaper
# is set; Fedora builds it with that path set to Fedora's own wallpaper,
# /usr/share/backgrounds/images/default.jxl (from desktop-backgrounds-compat).
# Pointing that path at our image works whatever the monitors are called,
# where Xfce's own setting is per monitor name (monitorHDMI-1, ...), which
# differs per machine and cable. The .jxl name is only the path Xfce looks
# for: the image loader goes by the content, a PNG here.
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
