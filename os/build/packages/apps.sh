#!/usr/bin/env bash
# The apps from the distro repos (and the Ghostty COPR), on top of the desktop
# (desktop.sh, which also has the file manager). Their own step, so updating
# them rebuilds only this layer.
# Apps that aren't in any repo are in build/programs/.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh

pkgs=(
  chromium  # browser
  ghostty   # terminal (from the bind-mounted COPR repo scottames/ghostty)
)

dnf_install "${pkgs[@]}"
