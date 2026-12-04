#!/usr/bin/env bash
# Services and boot target.
set -euxo pipefail

# the display manager, ssh, automatic bootc updates, and the unattended
# Splashtop deploy (a no-op unless the installer wrote a deploy code)
systemctl enable \
  sddm \
  sshd \
  bootc-fetch-apply-updates.timer \
  splashtop-deploy.service

# The boot target (graphical) is set by a generator, not here:
# /usr/lib/systemd/system-generators/kiosk-graphical-target (see there).
# SDDM then autologins the kiosk user into Plasma.

# The session SDDM autologins into must exist: a Plasma update once dropped the
# X11 session without any error, and the kiosk then booted to a text login.
session=$(sed -n 's/^Session=//p' /etc/sddm.conf.d/kiosk.conf)
test -f "/usr/share/wayland-sessions/$session" || test -f "/usr/share/xsessions/$session" || {
  echo "services.sh: SDDM session '$session' doesn't exist" >&2
  exit 1
}
