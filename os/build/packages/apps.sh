#!/usr/bin/env bash
# The apps from the distro repos (plus Microsoft's VS Code repo), on top of the desktop (desktop.sh, which also has the file manager).
# Their own step, so updating them rebuilds only this layer.
# Apps that aren't in any repo are in build/programs/; apps with a folder of
# their own in apps/.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh
# shellcheck source=../lib/shortcuts.sh
source /tmp/lib/shortcuts.sh

pkgs=(
  chromium  # browser
  htop      # process viewer, in the terminal
  code      # editor (from Microsoft's repo, build/repos/vscode.repo); its settings:
            # ~/.config/Code/User/settings.json (in rootfs/usr/share/factory)
)

dnf_install "${pkgs[@]}"

desktop_shortcut /usr/share/applications/com.microsoft.VSCode.desktop
desktop_shortcut /usr/share/applications/htop.desktop # opens in the terminal (Terminal=true)
