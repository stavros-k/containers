#!/usr/bin/env bash
# GPU drivers, their own step so a variant that needs a different set (e.g.
# NVIDIA) can add it in its own stage without touching the shared layers.
# Runs before desktop.sh: the desktop (the X server) pulls Mesa in itself, so installed
# after it, these would already be in the desktop layer.
set -euxo pipefail
# shellcheck source=../lib/dnf.sh
source /tmp/lib/dnf.sh

pkgs=(
  mesa-dri-drivers    # GPU drivers (OpenGL)
  mesa-vulkan-drivers # Vulkan drivers: Unity games render via Vulkan where there is one
)

dnf_install "${pkgs[@]}"
