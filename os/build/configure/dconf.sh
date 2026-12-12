#!/usr/bin/env bash
# The desktop's settings (MATE keeps them in dconf): compiles the image's
# files, /etc/dconf/db/local.d/ (settings) and its locks/ (which of them are
# locked), into the "local" database, which Fedora's dconf profile
# (/etc/dconf/profile/user) reads for every user. dconf's own way, see
# dconf(7).
#
# dconf reads only the compiled database, never these files, so the image
# carries it as built here. Nothing on the machine recompiles it (dconf update
# runs only when packages change, and bootc machines don't install any).
set -euxo pipefail

dconf update
