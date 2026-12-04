# Kickstart: answers every installer question, so a PC installs unattended and
# reboots into the kiosk or store-server image. Used as is: what differs per
# ISO (kiosk or server, the login, the Splashtop code) comes as plain files in
# a kiosk/ folder on the installer ISO, which make-usb.sh puts there:
#   kiosk/image                  kiosk or server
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
files=/run/install/repo/kiosk

# The image to install (kiosk or server), under the name the machine follows
# for updates. registry.example.com is a placeholder for the registry.
echo "ostreecontainer --url=registry.example.com/fedora-custom/$(cat "$files/image"):stable" > /tmp/image.ks

# Where to download it from, and the login: the installer is its own temporary
# system, so it gets the same files the image has.
install -D -m 0644 "$files/50-kiosk-image.conf" /etc/containers/registries.conf.d/50-kiosk-image.conf
install -D -m 0600 "$files/auth.json" /etc/ostree/auth.json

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
# One-time code for the first-boot Splashtop deploy, in this machine's /etc
# only. splashtop-deploy.service deletes it once the machine is registered.
install -D -m 0600 /run/install/repo/kiosk/splashtop-deploy-code /mnt/sysimage/etc/kiosk/splashtop-deploy-code
%end
