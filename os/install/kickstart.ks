# Kickstart: answers every installer question, so a PC installs unattended and
# reboots into the kiosk or store-server image. Used as is: what differs per
# ISO (the image, the login, the Splashtop code) comes as plain files in
# a kiosk/ folder on the installer ISO, which make-usb.sh puts there:
#   kiosk/image                  the image to install, e.g.
#                                registry.it-escape.gr/fedora-custom/cube-kiosk:stable
#   kiosk/auth.json              the registry login (os/secrets/auth.json)
#   kiosk/splashtop-deploy-code  the one-time Splashtop deploy code
#   kiosk/50-kiosk-image.conf    the image's own mirror list
# The installer mounts its ISO at /run/install/repo.

text
lang en_US.UTF-8
keyboard us
timezone Europe/Athens --utc
network --bootproto=dhcp --device=link --activate
rootpw --lock

# The image and the disk layout: written by %pre.
%include /tmp/image.ks
%include /tmp/disk.ks

reboot

%pre --erroronfail
# Stop at the first failing command: --erroronfail only looks at the script's
# exit code, so without this a failed line goes unnoticed. The installer is a
# trimmed system (no `install`, for one): stick to cp, mkdir, chmod and such.
set -eu
files=/run/install/repo/kiosk

# The image to install, under the name the machine follows for updates.
echo "ostreecontainer --url=$(cat "$files/image")" > /tmp/image.ks

# Where to download it from, and the login: the installer is its own temporary
# system, so it gets the same files the image has.
mkdir -p /etc/containers/registries.conf.d /etc/ostree
cp "$files/50-kiosk-image.conf" /etc/containers/registries.conf.d/
cp "$files/auth.json" /etc/ostree/auth.json
chmod 0600 /etc/ostree/auth.json

# Install to the first internal disk (sda, nvme0n1, …): a whole disk, not
# removable, not on USB, so the boot stick is never picked. Wiped completely.
disk="$(lsblk -dn -o NAME,TYPE,RM,TRAN | awk '$2 == "disk" && $3 == 0 && $4 != "usb" { print $1; exit }')"
if [ -z "$disk" ]; then
  echo "kickstart: no internal disk found" >&2
  exit 1
fi
cat > /tmp/disk.ks <<EOF
ignoredisk --only-use=$disk
zerombr
clearpart --all --initlabel --disklabel=gpt
reqpart --add-boot
part / --grow --fstype=xfs
EOF
%end

# Outside the installed system (--nochroot), so it can still read the ISO; the
# installed system is at /mnt/sysimage.
%post --nochroot --erroronfail
set -eu # see %pre
# One-time code for the first-boot Splashtop deploy, in this machine's /etc
# only. splashtop-deploy.service deletes it once the machine is registered.
mkdir -p /mnt/sysimage/etc/kiosk
chmod 0700 /mnt/sysimage/etc/kiosk
cp /run/install/repo/kiosk/splashtop-deploy-code /mnt/sysimage/etc/kiosk/
chmod 0600 /mnt/sysimage/etc/kiosk/splashtop-deploy-code
%end
