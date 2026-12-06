#!/usr/bin/env bash
# Turn off what packages we keep bring along, by editing their .desktop files:
#   hide       menu entries: NoDisplay=true takes one out of the menu (and the
#              Settings Manager) but leaves it working, so it still opens by
#              name or as a default app. File names from /usr/share/applications.
#   autostart  programs started at login: Hidden=true turns one off (for every
#              user). File names from /etc/xdg/autostart.
set -euxo pipefail

# set_key FILE KEY: add KEY=true to FILE's [Desktop Entry] group.
set_key() {
  local f=$1 key=$2
  # fail if a package renamed or dropped it, or sets the key already, rather
  # than quietly do nothing
  test -f "$f"
  if grep -q "^$key=" "$f"; then
    echo "$key already set: $f" >&2
    exit 1
  fi
  # right under the [Desktop Entry] header: some files have more groups after
  # it ([Desktop Action ...]), where the key would mean nothing
  sed -i "0,/^\[Desktop Entry\]\$/s//&\n$key=true/" "$f"
  grep -qx "$key=true" "$f"
}

hide=(
  xfce4-mail-reader.desktop        # "Mail Reader": opens the preferred mail app; there's none
  xfce4-web-browser.desktop        # "Web Browser", "Terminal Emulator", "File Manager":
  xfce4-terminal-emulator.desktop  # Xfce's stand-ins for the preferred apps, the same
  xfce4-file-manager.desktop       # as Chromium's, Ghostty's and Thunar's own entries
  xfce4-session-logout.desktop     # "Log Out": autologin logs straight back in; the panel's
                                   # actions button (shut down, restart) stays
  xfce-workspaces-settings.desktop # "Workspaces": all its settings are locked (xfwm4.xml)
  thunar-bulk-rename.desktop       # "Bulk Rename": Thunar's renamer for many files at once
  xfce4-color-settings.desktop     # "Color Profiles": monitor/printer ICC profiles (colord)
  xfce4-accessibility-settings.desktop # "Accessibility": sticky/slow keys, mouse emulation
  xfce4-mime-settings.desktop      # "Default Applications": the image's choices win
                                   # anyway (~/.config/xfce4/helpers.rc and
                                   # xfce-mimeapps.list, enforced)
)

autostart=(
  geoclue-demo-agent.desktop # geoclue2's location agent: nothing here asks for the
                             # machine's location (the package stays, xdg-desktop-portal
                             # requires it)
)

for f in "${hide[@]}"; do
  set_key "/usr/share/applications/$f" NoDisplay
done
for f in "${autostart[@]}"; do
  set_key "/etc/xdg/autostart/$f" Hidden
done
