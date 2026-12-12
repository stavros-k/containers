# shellcheck shell=bash
# desktop_shortcut LAUNCHER: put an app on the kiosk user's desktop. LAUNCHER
# is the app's own .desktop file, from /usr/share/applications (packages) or
# /usr/local/share/applications (our own); call it right after installing the
# app, so a renamed launcher fails the build instead of a boot. Sourced, not
# run (see Containerfile for where it's mounted).
#
# Writes /usr/lib/tmpfiles.d/kiosk-desktop-shortcut-<launcher>.conf, which
# copies the launcher to the desktop at every boot (systemd-tmpfiles-setup,
# like build/configure/enforce.sh), after rootfs/usr/lib/tmpfiles.d/
# kiosk-desktop-shortcuts.conf has removed all of ours (see there). Copies,
# owned by the user, rather than symlinks: Caja (which draws the desktop)
# badges symlinks (an arrow) and files the user can't write (a lock), covering
# half the icon, and there's no setting to turn them off. It runs any launcher
# in ~/Desktop without asking. Ours are named kiosk-<launcher>.desktop (the
# desktop shows each one's Name=, not the file name), so they can be told from
# the user's own files there.
desktop_shortcut() {
  local name=${1##*/}
  test -f "$1" || { echo "desktop_shortcut: no $1" >&2; return 1; }
  echo "C /var/home/kiosk/Desktop/kiosk-$name 0644 kiosk kiosk - $1" \
    >"/usr/lib/tmpfiles.d/kiosk-desktop-shortcut-${name%.desktop}.conf"
}
