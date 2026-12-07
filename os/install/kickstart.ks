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
# Not zram either: the installer's own swap in RAM, listed as a plain disk.
disk="$(lsblk -dn -o NAME,TYPE,RM,TRAN | awk '$1 !~ /^zram/ && $2 == "disk" && $3 == 0 && $4 != "usb" { print $1; exit }')"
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

# Outside the installed system (--nochroot), so it can still read the ISO.
# /mnt/sysimage is the disk's raw root, not the installed system: that system's
# /etc is in its deployment, /mnt/sysimage/ostree/deploy/<os>/deploy/<id>.0/etc.
%post --nochroot --erroronfail --interpreter=/bin/bash
set -eu # see %pre
set -- /mnt/sysimage/ostree/deploy/*/deploy/*.0/etc
if [ $# -ne 1 ] || [ ! -d "$1" ]; then
  echo "kickstart: expected one deployment, found: $*" >&2
  exit 1
fi
etc=$1

# One-time code for the first-boot Splashtop deploy, in this machine's /etc
# only. splashtop-deploy.service deletes it once the machine is registered.
mkdir -p "$etc/kiosk"
chmod 0700 "$etc/kiosk"
cp /run/install/repo/kiosk/splashtop-deploy-code "$etc/kiosk/"
chmod 0600 "$etc/kiosk/splashtop-deploy-code"

# Undo what the installer writes on its own, so the image alone decides these:
# each file goes back to the image's version (an ostree deployment keeps the
# image's /etc in usr/etc), or is removed where the image has none.
# Kept: fstab (mounts / and /boot), machine-id and the SSH host keys.
reset=(
  # Empty, so the machine would be "fedora". The image's is kiosk-????????
  # (server-???????? on the store server): systemd fills each ? with a hex
  # digit from the machine-id, a fixed name per machine. The RMM renames it
  # later (hostnamectl), a local change that stays.
  hostname
  # multi-user (text mode). The image boots graphical anyway, via
  # /usr/lib/systemd/system-generators/kiosk-graphical-target (which wins over
  # /etc); removed so /etc doesn't say otherwise.
  systemd/system/default.target
  # From the lang and keyboard commands above, which the installer requires;
  # the image's defaults are the same.
  locale.conf
  vconsole.conf
  X11/xorg.conf.d/00-keyboard.conf
  # Installer leftovers.
  sysconfig/anaconda
  crypttab
)
image_etc=${etc%/etc}/usr/etc
for f in "${reset[@]}"; do
  if [ -e "$image_etc/$f" ]; then
    cp -a "$image_etc/$f" "$etc/$f"
  else
    rm -f "$etc/$f"
  fi
done

# A DHCP profile tied to the install's network card name; NetworkManager does
# DHCP on every card by default.
rm -f "$etc"/NetworkManager/system-connections/*.nmconnection
%end
