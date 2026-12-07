#!/usr/bin/env bash
# Build an installer ISO: Fedora's stock network installer with our kickstart
# and its files on it. Booting it (USB stick, JetKVM virtual media) wipes the
# internal disk and installs the image unattended, downloading it from the
# store server's cache, HQ's, or the registry.
#
#   make-usb.sh kiosk|server <output.iso>
#
# The machine installs registry.it-escape.gr/fedora-custom/cube-<kiosk|server>:stable
# and then follows it for updates.
#
# Needs in os/secrets/ (not in git, same folder the image build uses):
#   auth.json              the registry login
#   splashtop-deploy-code  the one-time Splashtop deploy code
# The ISO holds both: keep it private, and rotate both if a stick is lost.
#
# Rebuild only when the login, the Splashtop code or the Fedora release
# changes: the ISO doesn't contain the image, so new image builds don't need a
# new ISO.
#
# Runs Fedora's mkksiso in a Fedora container (Docker, or DOCKER=podman). The
# Fedora installer download (about 1.3 GB) is kept in ~/.cache/kiosk-usb.
set -euo pipefail

variant=${1:?usage: make-usb.sh kiosk|server <output.iso>}
out=${2:?usage: make-usb.sh kiosk|server <output.iso>}
case $variant in
  kiosk | server) ;;
  *) echo "make-usb.sh: first argument must be kiosk or server, not '$variant'" >&2; exit 1 ;;
esac
image=registry.it-escape.gr/fedora-custom/cube-$variant:stable
docker=${DOCKER:-docker}
here=$(cd "$(dirname "$0")" && pwd)
os=$(dirname "$here")


# Fedora's network installer, checked against Fedora's checksum file.
release=45
iso=Fedora-Everything-netinst-x86_64-45-1.4.iso
checksum=Fedora-Everything-45-1.4-x86_64-CHECKSUM
base=https://dl.fedoraproject.org/pub/fedora/linux/releases/$release/Everything/x86_64/iso

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The files the kickstart reads from the ISO (see kickstart.ks).
mkdir "$work/kiosk"
echo "$image" > "$work/kiosk/image"
cp "$os/secrets/auth.json" "$os/secrets/splashtop-deploy-code" "$work/kiosk/"
cp "$os/apps/updates/files/usr/share/factory/etc/containers/registries.conf.d/50-kiosk-image.conf" "$work/kiosk/"
cp "$here/kickstart.ks" "$work/kickstart.ks"

cache=${XDG_CACHE_HOME:-$HOME/.cache}/kiosk-usb
mkdir -p "$cache"
if [ ! -f "$cache/$iso" ]; then
  curl -fL --retry 3 -o "$cache/$iso.part" "$base/$iso"
  mv "$cache/$iso.part" "$cache/$iso"
fi
curl -fsSL --retry 3 -o "$work/$checksum" "$base/$checksum"

# The single-quoted script expands $ISO and $CHECKSUM inside the container.
# --privileged: mkksiso rebuilds the installer's UEFI boot image (so UEFI boots
# get the kickstart too), which needs a loop device.
# shellcheck disable=SC2016
"$docker" run --rm --privileged --platform linux/amd64 \
  -v "$cache:/iso:ro" -v "$work:/work" -w /work \
  -e ISO="$iso" -e CHECKSUM="$checksum" \
  "quay.io/fedora/fedora:$release" sh -euc '
    dnf -y -q install lorax xorriso >/dev/null
    (cd /iso && grep -E "^SHA256 \($ISO\)" "/work/$CHECKSUM" | sha256sum -c -)
    mkksiso --ks kickstart.ks --add kiosk -c "inst.text" "/iso/$ISO" out.iso
  '

mv "$work/out.iso" "$out"
chmod 0600 "$out" # it holds the login and the Splashtop code
echo "make-usb.sh: wrote $out ($image)"
