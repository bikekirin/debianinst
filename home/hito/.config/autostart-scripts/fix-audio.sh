#!/bin/bash
for i in $(seq 1 20); do
    if pactl info >/dev/null 2>&1; then
        pactl set-card-profile alsa_card.pci-0000_00_1f.3-platform-adl_rt5682_def output:stereo-fallback 2>/dev/null || pactl set-card-profile 0 output:stereo-fallback 2>/dev/null
        break
    fi
    sleep 1
done
