#!/usr/bin/env bash
# Services and boot target.
set -euxo pipefail

# Enabled in /usr, not /etc, so they can't be switched off: `systemctl
# disable` only removes the links in /etc, and bootc keeps a local change to
# /etc for good. (Only `systemctl mask` still stops one.) systemctl makes the
# links from each unit's [Install] section, then they move to
# /usr/lib/systemd/system, where packages put the links of units they enable
# for good. Disabled first: a unit the base image already enabled (sshd) has
# its links in /etc, and enable wouldn't make new ones.
units=(
  sddm.service                       # the display manager (and display-manager.service)
  sshd.service
  bootc-fetch-apply-updates.timer    # automatic updates, staged only (its drop-ins)
  SRStreamer.service                 # Splashtop Streamer
  splashtop-deploy.service           # registers it, once (a no-op without a deploy code)
  greenboot-healthcheck.service      # boot checks, and the update rollback trigger
)
systemctl disable --quiet "${units[@]}"
before=$(find /etc/systemd/system -type l | sort)
systemctl enable "${units[@]}"
comm -13 <(echo "$before") <(find /etc/systemd/system -type l | sort) | while read -r link; do
  dest=/usr/lib/systemd/system/${link#/etc/systemd/system/}
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "services.sh: $dest already exists" >&2
    exit 1
  fi
  mkdir -p "$(dirname "$dest")"
  mv "$link" "$dest"
done

# The boot target (graphical) is set by a generator, not here:
# /usr/lib/systemd/system-generators/kiosk-graphical-target (see there).
# SDDM then autologins the kiosk user into Xfce.

# The session SDDM autologins into must exist: a Plasma update once dropped the
# X11 session without any error, and the kiosk then booted to a text login.
session=$(sed -n 's/^Session=//p' /etc/sddm.conf.d/kiosk.conf)
test -f "/usr/share/wayland-sessions/$session" || test -f "/usr/share/xsessions/$session" || {
  echo "services.sh: SDDM session '$session' doesn't exist" >&2
  exit 1
}
