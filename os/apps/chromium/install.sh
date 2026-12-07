#!/usr/bin/env bash
# Chromium, the browser (and viewer for documents and pictures): its package,
# from Fedora, and a shortcut on the kiosk desktop. Its config (files/,
# restored every boot): command-line flags (/etc/chromium/chromium.conf) and
# policies (/etc/chromium/policies/managed/kiosk.jsonc). Where the desktop uses
# it (the panel, the preferred browser, what it opens by default): the
# desktop's own config. Run at build time (see Containerfile).
set -euxo pipefail
# shellcheck source=../../build/lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../../build/lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

dnf_install chromium
desktop_shortcut /usr/share/applications/chromium-browser.desktop
