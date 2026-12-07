#!/usr/bin/env bash
# Install one app (apps/<name>, mounted at /tmp/app; see Containerfile): its
# files/ first, a tree mirroring / (so its install.sh can use them: a service
# user to create, a launcher to put on the desktop), then its install.sh.
# Run, not sourced.
set -euxo pipefail

if [ -d /tmp/app/files ]; then
  cp -R /tmp/app/files/. /
fi
bash /tmp/app/install.sh
