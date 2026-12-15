#!/bin/sh
# 全ワークスペース（1〜10）の配置とアプリを保存する
for n in 1 2 3 4 5 6 7 8 9 10; do
    "$HOME/.local/bin/i3-resurrect" save -w "$n" -p session 2>/dev/null || true
done
notify-send "i3セッションを保存しました" 2>/dev/null || true
