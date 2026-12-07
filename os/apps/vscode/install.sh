#!/usr/bin/env bash
# VS Code, the editor: its package (code), from Microsoft's repo, and a
# shortcut on the kiosk desktop. Its settings (files/, restored every boot):
# ~/.config/Code/User/settings.json. What it opens by default (text, scripts):
# the desktop's xfce-mimeapps.list. Run at build time (see Containerfile).
set -euxo pipefail
source /build/lib/dnf.sh
source /build/lib/shortcuts.sh

# Microsoft's repo, for this install only
cp /tmp/apps/vscode/vscode.repo /etc/yum.repos.d/
dnf_install code
rm /etc/yum.repos.d/vscode.repo

desktop_shortcut /usr/share/applications/com.microsoft.VSCode.desktop
