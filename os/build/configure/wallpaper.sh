#!/usr/bin/env bash
# Our wallpaper as the desktop's default, on every monitor.
#
# Xfce's desktop (xfdesktop) shows a fixed fallback file wherever no wallpaper
# is set; Fedora builds it with that path set to Fedora's own wallpaper,
# /usr/share/backgrounds/images/default.jxl (from desktop-backgrounds-compat).
# Pointing that path at our image works whatever the monitors are called,
# where Xfce's own setting is per monitor name (monitorHDMI-1, ...), which
# differs per machine and cable. The .jxl name is only the path Xfce looks
# for: the image loader goes by the content, a PNG here.
#
# The image is each branding's own (rootfs-cube/ and the like), always at
# /usr/share/backgrounds/desktop.png, so this script serves them all.
#
# Made here rather than kept as a symlink in git, which Windows checkouts turn
# into a plain text file. Runs after the branding's COPY, which brings the image.
set -euxo pipefail

fallback=/usr/share/backgrounds/images/default.jxl
ours=/usr/share/backgrounds/desktop.png

# Fail rather than quietly do nothing if Fedora ever moves the fallback.
test -e "$fallback"
test -f "$ours"
ln -sfr "$ours" "$fallback"
