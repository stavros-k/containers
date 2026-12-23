#!/usr/bin/env bash
# GPU drivers, their own step so a variant that needs a different set (e.g.
# NVIDIA) can add it in its own stage without touching the shared layers.
# Runs before desktop.sh: the desktop (the X server) pulls Mesa in itself, so installed
# after it, these would already be in the desktop layer.
set -euxo pipefail
source /build/lib/dnf.sh

pkgs=(
  mesa-dri-drivers    # GPU drivers (OpenGL)
  mesa-vulkan-drivers # Vulkan drivers: Unity games render via Vulkan where there is one
  intel-media-driver  # Intel video decoding on the GPU (VA-API), with H.264 and HEVC:
                      # Fedora's own (libva-intel-media-driver) has both removed, and
                      # Chromium plays HEVC only through the GPU. From RPM Fusion
)

# RPM Fusion nonfree, for this install only
cp /tmp/rpmfusion-nonfree.repo /etc/yum.repos.d/
dnf_install "${pkgs[@]}"
rm /etc/yum.repos.d/rpmfusion-nonfree.repo
