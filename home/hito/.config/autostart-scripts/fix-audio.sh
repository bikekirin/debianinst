#!/bin/bash
for i in $(seq 1 20); do
    if pactl info >/dev/null 2>&1; then
        pactl set-card-profile 0 output:stereo-fallback
        break
    fi
    sleep 1
done
