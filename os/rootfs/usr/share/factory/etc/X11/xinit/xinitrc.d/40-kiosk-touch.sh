# shellcheck shell=sh
# GTK 3 apps take a tap as a mouse click (the X server's pointer events made
# from the touch) instead of handling the touch themselves: GTK 3's own touch
# handling on X11 closes a dropdown, and other popup menus, as soon as the tap
# that opened it ends. The cost: dragging a finger in a GTK 3 app drags like a
# mouse (selects) rather than scrolling. GTK 4 apps (Ghostty), Chromium, VS
# Code and the games don't read this. Sourced by the X session's startup
# (SDDM's Xsession), so everything the session starts gets it.
export GDK_CORE_DEVICE_EVENTS=1
