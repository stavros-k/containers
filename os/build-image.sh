#!/usr/bin/env bash
# Build the images, optionally push them.
#   ./build-image.sh kiosk|server|all [--push]
#
# Each image is tagged twice: :stable, the tag machines follow for updates,
# and its version, e.g. :45.20261204.1a2b3c4, to find or roll back to a
# specific build. The version also goes into the image's labels (see the cube
# stage in the Containerfile): <Fedora major>.<build date>.<commit>, -dirty
# when there are uncommitted changes under os/.
set -euo pipefail
cd "$(dirname "$0")"

# Pushes go through the registry's own port (no upload timeout; see the
# registry's compose file). Machines pull the same images through 443.
registry=registry.it-escape.gr:61500/fedora-custom

case "${1:-}" in
  kiosk | server) targets=("$1") ;;
  all) targets=(kiosk server) ;;
  *)
    echo "usage: $0 kiosk|server|all [--push]" >&2
    exit 2
    ;;
esac
push=false
[ "${2:-}" = --push ] && push=true

# Fedora major from the base image line, e.g. 45
fedora=$(sed -n 's|^FROM quay.io/fedora/fedora-bootc:\([0-9]*\) .*|\1|p' Containerfile)
[ -n "$fedora" ] || {
  echo "build-image.sh: no Fedora version in the Containerfile's FROM line" >&2
  exit 1
}
revision=$(git rev-parse HEAD)
version="$fedora.$(date -u +%Y%m%d).$(git rev-parse --short=7 HEAD)"
[ -z "$(git status --porcelain -- .)" ] || version+=-dirty
created=$(date -u +%Y-%m-%dT%H:%M:%SZ)
# the repo's web address, from its git remote (git@host:org/repo.git or
# https://host/org/repo.git), so it follows the repo when it moves
source=$(git remote get-url origin | sed -E 's|^git@([^:]+):|https://\1/|; s|\.git$||')

for t in "${targets[@]}"; do
  image=$registry/cube-$t
  docker build --platform linux/amd64 -f Containerfile --target "$t" \
    --build-arg VERSION="$version" \
    --build-arg REVISION="$revision" \
    --build-arg CREATED="$created" \
    --build-arg SOURCE="$source" \
    -t "$image:stable" -t "$image:$version" .
  echo "built $image:$version"
done

if $push; then
  for t in "${targets[@]}"; do
    image=$registry/cube-$t
    docker push "$image:$version"
    docker push "$image:stable"
  done
fi
