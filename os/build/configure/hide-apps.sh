#!/usr/bin/env bash
# Turn off what packages we keep bring along, by editing their .desktop files:
#   hide       menu entries: NoDisplay=true takes one out of the menu (and the
#              Control Center) but leaves it working, so it still opens by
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
  mate-about-me.desktop          # "About Me": the user's name, photo and password;
                                 # the kiosk user's are the image's (user.sh)
  mate-at-properties.desktop     # "Assistive Technologies": screen reader, magnifier
  mate-default-applications-properties.desktop
                                 # "Preferred Applications": the image's choices win
                                 # anyway (mate-mimeapps.list, and the terminal:
                                 # apps/ghostty)
  mate-font-viewer.desktop       # "Font Viewer" (mate-control-center): previews a
                                 # font file, nothing a kiosk needs
  conky.desktop                  # Conky's own launcher: would start a second, default
                                 # Conky; ours starts at login (apps/conky)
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
