#!/usr/bin/env bash
# The keyring (secret service), where apps keep sign-ins and the keys they
# encrypt their own data with: oo7, Fedora's own, from Fedora. Always open, so
# no app ever prompts: the drop-in in files/ unlocks it with a fixed password.
# Started at login for every user (build/configure/services.sh). Wiped at boot
# (files/…/tmpfiles.d/kiosk-keyring.conf, see there for keeping it on a
# machine). Run at build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh

dnf_install oo7-daemon
