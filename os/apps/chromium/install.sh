#!/usr/bin/env bash
# Chromium, the browser (and viewer for documents and pictures): its package,
# from Fedora, and a shortcut on the kiosk desktop. Its config (files/,
# restored every boot): command-line flags (/etc/chromium/chromium.conf) and
# policies (/etc/chromium/policies/managed/kiosk.jsonc). Where the desktop uses
# it (the panel, the preferred browser, what it opens by default): the
# desktop's own config. Run at build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

# pciutils-libs: libpci, which Chromium loads at startup to identify the GPU.
# Nothing requires it, but without it Chromium sees an unknown GPU and turns
# off hardware video decoding, and with it HEVC, which it plays only that way.
dnf_install chromium pciutils-libs
desktop_shortcut /usr/share/applications/chromium-browser.desktop
