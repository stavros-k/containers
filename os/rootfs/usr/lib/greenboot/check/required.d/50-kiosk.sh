#!/usr/bin/env bash
# Greenboot's check of a kiosk boot (greenboot-healthcheck.service, every boot).
# A failure marks the boot red: greenboot reboots, and when a new image fails
# GREENBOOT_MAX_BOOT_ATTEMPTS boots in a row (3, /etc/greenboot/greenboot.conf)
# GRUB boots the previous one.
#
# Only what a broken image breaks: never the network, the registry or the
# store server, which fail on a good image too and would roll it back.
set -euo pipefail

# The check runs early in boot while the desktop is still starting (SDDM isn't
# ordered after it), so each item gets time to come up. Splashtop starts after
# network-online.target, which waits up to a minute without a network.
wait_for() {
  local what=$1
  shift
  for _ in $(seq 180); do
    "$@" && return 0
    sleep 1
  done
  echo "50-kiosk.sh: $what" >&2
  return 1
}

wait_for "SDDM isn't running" systemctl is-active --quiet sddm.service
wait_for "no Xfce session for the kiosk user" pgrep -u kiosk -x xfce4-session
wait_for "Splashtop Streamer isn't running" systemctl is-active --quiet SRStreamer.service
