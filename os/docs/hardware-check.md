# Packages to drop once we know the fleet's hardware

Large packages that only some hardware uses. Check what the kiosks actually
have, then drop what none of them needs. Sizes are installed sizes (Fedora 45).

On a kiosk:

```sh
lspci -nnk | grep -A3 -iE 'vga|3d|display|network'  # GPU and Wi-Fi, with the driver in use
lsusb                                               # USB Wi-Fi dongles
```

## Ours: drop from our own build

| Package               | Size   | Pulled in by                              | Needed when                                                                                                                                                                                                                         |
| --------------------- | ------ | ----------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `intel-mediasdk`      | 24 MB  | optional extra of `libvpl` (desktop step) | Intel Quick Sync on 5th–11th gen Intel CPUs, for apps that use it (GStreamer, FFmpeg). Chromium decodes video through VA-API instead. To drop: add it to `dnf_excludes` (build/lib/dnf.sh).                                         |
| `mesa-vulkan-drivers` | 174 MB | build/packages/drivers.sh                 | Unity games render through Vulkan when it's there and fall back to OpenGL without it. Test the room games without it (Unity's `-force-glcore` flag) before dropping. To drop: delete it from drivers.sh (nothing else pulls it in). |
