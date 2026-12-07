#!/usr/bin/env bash
# Install Angry IP Scanner: finds what's on the LAN (IP, hostname, MAC address
# and vendor, open ports), from a range it suggests for the local network. Not
# in Fedora's repos: its official RPM, which dnf installs straight from the
# release URL along with its one dependency, Java (Fedora's OpenJDK). Ships its
# own launcher. Run at build time via a bind mount (see Containerfile).
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

# renovate: datasource=github-releases depName=angryip/ipscan
version=3.12.2

dnf_install "https://github.com/angryip/ipscan/releases/download/${version}/ipscan-${version}-1.x86_64.rpm"
desktop_shortcut /usr/share/applications/net.azib.ipscan.desktop
