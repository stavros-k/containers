# shellcheck shell=bash
# add_to_group USER GROUP: make USER a member of one of the base image's groups
# (dialout, video, render, input, …). Sourced, not run (see Containerfile for
# where it's mounted).
#
# Fedora's bootc images keep those groups in /usr/lib/group (read through
# nss-altfiles), not /etc/group. usermod, gpasswd and sysusers' m lines only
# edit /etc/group, so for these the membership goes into /usr/lib/group
# itself: bootc's documented way for an image (bootc-users-and-groups(7)).
# Being in /usr, it reaches every machine with the next update, including
# ones already installed, with no state in /etc. Groups a package creates
# (docker, …) are in /etc/group instead: for those, use an m line in
# sysusers.d/kiosk.conf.
add_to_group() {
  local user=$1 group=$2 file=/usr/lib/group
  # The group's line, e.g. dialout:x:18: (members last, comma-separated)
  local line
  line=$(grep "^$group:" "$file") || {
    echo "add_to_group: no $group in $file (a package's group? use an m line)" >&2
    return 1
  }
  local members=${line##*:}
  if [ -z "$members" ]; then
    members=$user
  else
    members=$members,$user
  fi
  # The file without that line, then the line with the new member. Written in
  # place (not replaced), so the file keeps its mode and owner.
  local others
  others=$(grep -v "^$group:" "$file")
  printf '%s\n%s\n' "$others" "${line%:*}:$members" >"$file"
  # Fail the build if it didn't take.
  grep -qw "$group" <<<"$(id -nG "$user")"
}
