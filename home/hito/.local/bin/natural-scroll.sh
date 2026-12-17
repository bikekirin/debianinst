#!/bin/sh
# UTM's virtual pointer devices may appear shortly after the X session starts.
sleep 3
for device in "QEMU QEMU USB Tablet" "QEMU QEMU USB Mouse"; do
    if xinput list --name-only 2>/dev/null | grep -Fxq "$device"; then
        xinput set-prop "$device" "libinput Natural Scrolling Enabled" 1 2>/dev/null || true
    fi
done
