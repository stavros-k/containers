#!/usr/bin/env bash
# Starship, the shell prompt. It's not in Fedora's repos and has no trusted
# COPR, so we fetch Starship's official release binary; unpack() is in
# build/lib/install.sh. Its files (files/, restored every boot): turned on for
# bash in /etc/profile.d/starship.sh, configured in ~/.config/starship.toml.
# Run at build time (see Containerfile).
set -euxo pipefail
# shellcheck source=../../build/lib/install.sh
source /tmp/lib/install.sh

# renovate: datasource=github-releases depName=starship/starship
version=1.27.0

cd "$(mktemp -d)"
curl -fsSL -o starship.tar.gz "https://github.com/starship/starship/releases/download/v${version}/starship-x86_64-unknown-linux-gnu.tar.gz"

# The tarball holds just the binary, no top-level dir.
unpack starship.tar.gz /usr/local/lib/starship
test -x /usr/local/lib/starship/starship
ln -sfr /usr/local/lib/starship/starship /usr/local/bin/starship
