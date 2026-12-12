# shellcheck shell=bash
# dnf helpers for the build scripts. Sourced, not run (see Containerfile for
# where it's mounted).

# Packages kept out of the image, whichever step would pull them in. Meant for
# weak deps the stack drags in that a kiosk never wants; excluding something a
# listed package hard-requires fails the install, which is the signal to drop
# it here instead.
dnf_excludes=(
  mate-screensaver         # blanks and locks the screen when idle; a kiosk does neither
  mate-power-manager       # would set display, power keys and sleep a second time (see
                           # desktop.sh); it also crashes without UPower (not installed)
  mate-notification-daemon # notification popups (see desktop.sh)
  qt6-qtvirtualkeyboard    # SDDM's on-screen keyboard (sddm-x11 recommends it): only
                           # for its login screen, which autologin skips, and off
                           # there unless configured (InputMethod=)
  fortune-mod              # sayings for mate-panel's "Fish" applet, which isn't used
  blueman-caja             # "Send via Bluetooth" in the file manager (comes on its own
                           # with caja + blueman), and the Python plugin host it needs
  ibus                     # input methods for CJK and similar scripts (~150 MB)
  localsearch              # file indexer (Tracker "File System Miner"): crawls the disk
                           # in the background for desktop search, which nothing here
                           # uses. Nothing requires it; it came in as an optional extra
)

# dnf_install PKG...: install packages (minus the excludes above), then clean up
# after dnf in the same step.
#
# No reposdir override: extra .repo files go straight into /etc/yum.repos.d
# (each app's install.sh copies its own in), so dnf picks them up via its own
# defaults and keeps finding the base repos wherever the distro puts them.
# (Pointing reposdir at an explicit list used to work, but Fedora 46 moved the
# base repos to /usr/share/dnf5/repos.d and the override silently hid every
# one of them.)
# dnf auto-imports each repo's declared gpgkey under `-y`.
dnf_install() {
  dnf -y install "${dnf_excludes[@]/#/--exclude=}" "$@"
  dnf_clean
  # /run is runtime-only too, but best-effort: the builder keeps its own
  # resolv.conf mounted under /run/systemd, which can't be removed and isn't
  # committed to the layer anyway.
  # shellcheck disable=SC2114 # deliberate: build-time leftovers only
  rm -rf /run/* 2>/dev/null || true
}

# Remove what a dnf run leaves behind. Call it at the end of every build step
# that runs dnf: each RUN is its own layer, and deleting files in a later step
# only hides them, they still ship in the layer that made them. The empty dirs
# dnf and the packages leave in /var are handled later by build/configure/var.sh.
dnf_clean() {
  dnf clean all
  # Build logs don't belong in the image: content under /var is applied only on
  # first boot and never again on update, so it just goes stale (bootc lint,
  # check var-log). Pure noise, so nothing has to recreate them.
  rm -f /var/log/dnf5.log*
  # dnf's repo state (countme markers) and lock: build-time only, recreated by
  # dnf whenever it runs again
  rm -rf /var/lib/dnf/repos /var/lib/dnf/system-repo.lock
  # dnf's runtime lock dir; /run isn't committed anyway, but lint flags it
  rm -rf /run/dnf
}
