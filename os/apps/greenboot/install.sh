#!/usr/bin/env bash
# Greenboot, the boot health check: when a new image fails its checks
# GREENBOOT_MAX_BOOT_ATTEMPTS boots in a row, it rolls the machine back to the
# image before. Checks: ours (files/usr/lib/greenboot/check/required.d/
# 50-kiosk.sh) and the default set's watchdog check; its config:
# files/usr/share/factory/etc/greenboot/greenboot.conf (enforced). The
# watchdog itself: /usr/lib/systemd/system.conf.d/50-kiosk-watchdog.conf, in
# rootfs/. Its service is locked on in build/configure/services.sh. Run at
# build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh

dnf_install greenboot greenboot-default-health-checks
