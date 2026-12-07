#!/usr/bin/env bash
# SSH, for remote access: its server (openssh-server), from Fedora, and our
# login policy (files/…/sshd_config.d/30-kiosk-auth.conf, enforced; see there).
# Its service is locked on in build/configure/services.sh. Run at build time
# (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh

dnf_install openssh-server
