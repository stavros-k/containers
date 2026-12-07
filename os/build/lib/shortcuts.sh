# shellcheck shell=bash
# desktop_shortcut LAUNCHER: put an app on the kiosk user's desktop. LAUNCHER
# is the app's own .desktop file, from /usr/share/applications (packages) or
# /usr/local/share/applications (our own); call it right after installing the
# app, so a renamed launcher fails the build instead of a login. Sourced, not
# run (see Containerfile for where it's mounted).
#
# Adds it to /usr/share/kiosk/desktop-shortcuts.list, which
# /usr/libexec/kiosk/desktop-shortcuts (apps/desktop-shortcuts) reads at every
# login (see there).
desktop_shortcut() {
  local list=/usr/share/kiosk/desktop-shortcuts.list
  test -f "$1" || { echo "desktop_shortcut: no $1" >&2; return 1; }
  if [ ! -f "$list" ]; then
    install -d "${list%/*}"
    echo "# Generated at build time by desktop_shortcut (os/build/lib/shortcuts.sh)." >"$list"
  fi
  grep -qxF "$1" "$list" || echo "$1" >>"$list"
}
