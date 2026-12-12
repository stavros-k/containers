#!/usr/bin/env bash
# Image-owned config, reasserted over local drift on every boot: the one way
# the image enforces a whole file, in /etc or in the kiosk user's home. (The desktop's
# settings are enforced per setting, by dconf locks: rootfs/…/dconf/db/local.d/.)
#
# The canonical copies live in the read-only factory tree /usr/share/factory
# (rootfs/usr/share/factory in the repo), which mirrors absolute paths:
# systemd's own convention, so a tmpfiles C line with no source argument copies
# from /usr/share/factory/<path>. This script writes a pair of lines for every
# file in the repo's tree into /usr/lib/tmpfiles.d/kiosk-enforce.conf, applied
# by systemd-tmpfiles-setup.service (--create --remove) in sysinit, before sshd
# and the display manager read them. Together they always win, on every boot:
#   r  deletes whatever is at the path (the file, edited or not, a symlink, an
#      empty dir). tmpfiles runs every remove before any create, so
#   C  always finds the path empty and copies the factory file there.
# (C on its own skips a path that exists, hence the r.) The results are
# ordinary files: a live hotfix (vi, sed -i, chmod) works and lasts until the
# next boot, then the image's version is back. Anything meant to outlast a
# reboot goes through a rollout.
#
# Files in the kiosk user's home (var/home/kiosk/ in the tree) are for the
# settings a user's own file overrides: ~/.config/… wins over /etc/xdg/…, so
# a user's copy (saved by a settings dialog, say) would make the system one
# stop counting. Enforcing the user's file itself avoids that. Those belong to
# kiosk, so the apps can still save changes there (until the next boot), and
# every folder above them gets a d line, kiosk's and private (0700): tmpfiles
# would otherwise create a missing one as root's, and the session couldn't
# write in it.
#
# Generated rather than hand-written, so adding a file to the tree is all it
# takes. The list comes from the repo's trees, rootfs/usr/share/factory and each
# app's files/usr/share/factory (apps/<name>; bind-mounted at /tmp/factory and
# /tmp/apps), not the image's /usr/share/factory, which also holds Fedora's own
# files (pam.d, issue, …) that must stay untouched.
set -euxo pipefail

conf=/usr/lib/tmpfiles.d/kiosk-enforce.conf

# Mode per path; tmpfiles' C sets it rather than taking the factory copy's
# (git only carries the exec bit).
mode_for() {
  case "$1" in
    # root-only, like Fedora's own sshd_config and sshd_config.d files
    /etc/ssh/sshd_config.d/*) echo 0600 ;;
    # sudo refuses a sudoers file that's group/world-writable; 0440 is the norm
    /etc/sudoers.d/*) echo 0440 ;;
    *) echo 0644 ;;
  esac
}

home=/var/home/kiosk

trees=(/tmp/factory)
for tree in /tmp/apps/*/files/usr/share/factory; do
  if [ -d "$tree" ]; then trees+=("$tree"); fi
done
# paths TYPE: the absolute paths of that type (f, d) in every tree, each once,
# sorted (so parents come first)
paths() {
  for tree in "${trees[@]}"; do
    (cd "$tree" && find . -mindepth 1 -type "$1" -printf '/%P\n')
  done | sort -u
}

{
  echo "# Generated at build time by os/build/configure/enforce.sh (see there)."
  echo "# Apply by hand with: systemd-tmpfiles --create --remove $conf"
  echo "# (without --remove the r lines are skipped and nothing is restored)."
  # the folders above the home files, each once, parents first
  paths d | grep "^$home/" | while IFS= read -r d; do
    printf '\nd %s 0700 kiosk kiosk -\n' "$d"
  done
  paths f | while IFS= read -r path; do
    owner=root
    case "$path" in "$home"/*) owner=kiosk ;; esac
    printf '\nr %s - - - - -\n' "$path"
    printf 'C %s %s %s %s -\n' "$path" "$(mode_for "$path")" "$owner" "$owner"
  done
} >"$conf"

# Apply the /etc part now too, so the built image already carries the files
# and visudo checks the exact sudoers file that boot will write. Not the home
# part: /var isn't the image's to fill (see var.sh), boot creates those.
systemd-tmpfiles --create --remove --prefix=/etc "$conf"
visudo -c
