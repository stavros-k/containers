# shellcheck shell=bash
# desktop_shortcut LAUNCHER: put an app on the kiosk user's desktop. LAUNCHER
# is the app's own .desktop file, from /usr/share/applications (packages) or
# /usr/local/share/applications (our own); call it right after installing the
# app, so a renamed launcher fails the build instead of a boot. Sourced, not
# run (see Containerfile for where it's mounted).
#
# Writes /usr/lib/tmpfiles.d/kiosk-desktop-shortcut-<launcher>.conf, which
# copies the launcher to the desktop at every boot (systemd-tmpfiles-setup,
# like build/configure/enforce.sh) and marks the copy as ours with an extended
# attribute, user.kiosk.shortcut. Before that, kiosk-desktop-shortcuts.service
# (rootfs/usr/lib/systemd/system) has removed every marked file, so a dropped
# app loses its shortcut and the user's own files there stay.
#
# Copies, owned by the user, rather than symlinks: Caja (which draws the
# desktop) badges symlinks (an arrow) and files the user can't write (a lock),
# covering half the icon, and there's no setting to turn them off. It runs any
# launcher in ~/Desktop without asking. Under the launcher's own file name:
# for a launcher with DBusActivatable=true (Ghostty's), GLib starts the app by
# the D-Bus name the file name gives, so a renamed copy starts nothing.
desktop_shortcut() {
  local name=${1##*/}
  local dst=/var/home/kiosk/Desktop/$name
  test -f "$1" || { echo "desktop_shortcut: no $1" >&2; return 1; }
  printf '%s\n' \
    "C $dst 0644 kiosk kiosk - $1" \
    "t $dst - - - - user.kiosk.shortcut=1" \
    >"/usr/lib/tmpfiles.d/kiosk-desktop-shortcut-${name%.desktop}.conf"
}
