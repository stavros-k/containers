#!/usr/bin/env bash
# MQTT Explorer: shows everything on an MQTT broker as a topic tree. It
# subscribes to all topics (# and $SYS/#) as soon as it connects and keeps
# each topic's message history, which is why it's here rather than a newer
# client (MQTTX and the like need every subscription added by hand). Not in
# Fedora's repos, and upstream builds no RPM: its official .deb, unpacked by
# hand (the AppImage is the same app, but can't unpack itself in an emulated
# build). Run at build time (see Containerfile).
#
# Its settings (files/, restored every boot, build/configure/enforce.sh):
# ~/.config/MQTT-Explorer/settings.json, the one file the app keeps everything
# in (it reads no second file, environment variable or option): the dark theme,
# highlighting of topic updates, and the connection to the store server. Kept
# to what the image sets; the app adds the rest as it runs, so other settings
# and connections saved on a machine last until its next restart. Plain JSON,
# so no comments in it. The connection has no client id on purpose: the app's
# MQTT library then makes one up per session, and kiosks don't push each other
# off the broker.
set -euxo pipefail
source /build/lib/shortcuts.sh

# Every 0.4.0 build is a pre-release (the last stable one, 0.3.5, is from
# 2019). Renovate follows pre-releases of the version already pinned (here: a
# newer 0.4.0 beta, then 0.4.0 itself), but not ones of a later version
# (0.4.1-beta, 0.5.0-beta): those are a bump by hand.
# renovate: datasource=github-releases depName=thomasnordquist/MQTT-Explorer
version=0.4.0-beta.6

cd "$(mktemp -d)"
curl -fsSL -o mqtt-explorer.deb "https://github.com/thomasnordquist/MQTT-Explorer/releases/download/v${version}/MQTT-Explorer_${version}_amd64.deb"

# A .deb is an ar archive; the files are in its data.tar.xz, which 7z (already in the
# image) pulls out. Root-owned like the rest of /usr (--no-same-owner).
7z x -so mqtt-explorer.deb data.tar.xz | tar -xJ --no-same-owner

# The app ("opt/MQTT Explorer", an Electron app) under a name without a space,
# where our other unpacked apps live (build/lib/install.sh).
rm -rf /usr/local/lib/mqtt-explorer
mv "opt/MQTT Explorer" /usr/local/lib/mqtt-explorer
test -x /usr/local/lib/mqtt-explorer/mqtt-explorer
ln -sfr /usr/local/lib/mqtt-explorer/mqtt-explorer /usr/local/bin/mqtt-explorer

# No setuid on chrome-sandbox (the .deb's postinst sets it): the app turns
# Chromium's sandbox off itself (--no-sandbox, hard-coded in its
# src/electron.ts), so the helper is never used.

# Its icon (512x512), which the .deb puts in hicolor/0x0, a size no icon
# lookup matches. Our launcher (files/usr/local/share/applications/) uses it.
install -Dm0644 usr/share/icons/hicolor/0x0/apps/mqtt-explorer.png \
  /usr/local/share/icons/hicolor/512x512/apps/mqtt-explorer.png

desktop_shortcut /usr/local/share/applications/mqtt-explorer.desktop
