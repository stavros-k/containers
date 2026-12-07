#!/usr/bin/env bash
# arduino-cli, Arduino's command-line tool (the IDE is apps/arduino-ide). It's
# not in Fedora's repos and has no trusted COPR, so we fetch Arduino's official
# release binary; unpack() is in build/lib/install.sh.
# Run at build time (see Containerfile).
set -euxo pipefail
source /build/lib/install.sh

# renovate: datasource=github-releases depName=arduino/arduino-cli
version=1.6.0

cd "$(mktemp -d)"
curl -fsSL -o arduino-cli.tar.gz "https://github.com/arduino/arduino-cli/releases/download/v${version}/arduino-cli_${version}_Linux_64bit.tar.gz"

# The tarball holds the binary and its LICENSE.txt, no top-level dir.
unpack arduino-cli.tar.gz /usr/local/lib/arduino-cli
test -x /usr/local/lib/arduino-cli/arduino-cli
ln -sfr /usr/local/lib/arduino-cli/arduino-cli /usr/local/bin/arduino-cli

# no `arduino-cli version` check here: run as root at build time it tries to
# create /root/.arduino15 and errors out.
