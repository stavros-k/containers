#!/usr/bin/env bash
# The apps from the distro repos, on top of the desktop (desktop.sh, which
# also has the file manager). Their own step, so updating them rebuilds only
# this layer.
# Apps that aren't in any repo are in build/programs/; apps with a folder of
# their own in apps/.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh

pkgs=(
  chromium  # browser
)

dnf_install "${pkgs[@]}"
