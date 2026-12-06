#!/usr/bin/env bash
# Hide menu entries we don't want, from packages we keep: NoDisplay=true takes
# an entry out of the menu (and the Settings Manager) but leaves it working, so
# it still opens by name, from the panel's buttons, or as a default app.
# An entry to hide: its file name from /usr/share/applications.
set -euxo pipefail

hide=(
  xfce4-mail-reader.desktop        # "Mail Reader": opens the preferred mail app; there's none
  xfce4-web-browser.desktop        # "Web Browser": the same as Chromium's own entry; still
                                   # what the panel's browser button runs
  xfce4-session-logout.desktop     # "Log Out": autologin logs straight back in; the panel's
                                   # actions button (shut down, restart) stays
  xfce-workspaces-settings.desktop # "Workspaces": all its settings are locked (xfwm4.xml)
  thunar-bulk-rename.desktop       # "Bulk Rename": Thunar's renamer for many files at once
  xfce4-color-settings.desktop     # "Color Profiles": monitor/printer ICC profiles (colord)
  xfce4-mime-settings.desktop      # "Default Applications": would override the image's
                                   # default browser, terminal and file manager
                                   # (/etc/xdg/xfce4/helpers.rc) from the user's own file
)

for f in "${hide[@]}"; do
  f=/usr/share/applications/$f
  # fail if a package renamed or dropped it, or hides it already, rather than
  # quietly do nothing
  test -f "$f"
  if grep -q '^NoDisplay=' "$f"; then
    echo "already hidden: $f" >&2
    exit 1
  fi
  # right under the [Desktop Entry] header: some files have more groups after
  # it ([Desktop Action ...]), where the key would mean nothing
  sed -i '0,/^\[Desktop Entry\]$/s//&\nNoDisplay=true/' "$f"
  grep -qx 'NoDisplay=true' "$f"
done
