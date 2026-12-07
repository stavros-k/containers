#!/usr/bin/env bash
# Zot, the store's image cache (store server only): a pull-through cache of the
# image registry, so the kiosks of a store download each update from the
# internet once. Runs as a Podman quadlet; its files (files/): the quadlet
# (zot.container, see there), its config and its storage dir. Run at build time
# (see Containerfile).
#
# The cache logs in to the registry with the image's own login
# (/usr/lib/ostree/auth.json, from the base stage), but Zot wants it as
# { "<registry>": { "username": ..., "password": ... } }: decode each "auth"
# and split it at the first ":".
set -euxo pipefail

install -d /usr/lib/zot/secrets
umask 077
jq '.auths | map_values(.auth | @base64d | index(":") as $i | {username: .[:$i], password: .[$i+1:]})' \
  /usr/lib/ostree/auth.json >/usr/lib/zot/secrets/upstream.json
