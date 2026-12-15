#!/bin/sh
# 保存済みセッションがあれば復元し、無ければいつものアプリを開く
if [ -d "$HOME/.i3/i3-resurrect/session" ]; then
    for n in 1 2 3 4 5 6 7 8 9 10; do
        "$HOME/.local/bin/i3-resurrect" restore -w "$n" -p session 2>/dev/null || true
    done
else
    firefox-esr &
    wezterm &
fi
