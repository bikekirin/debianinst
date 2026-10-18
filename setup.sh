#!/bin/bash
set -e

# スクリプトが置かれているディレクトリ（リポジトリのルート）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Debian 環境セットアップを開始します ==="

# 1. 必要なパッケージのインストール
echo ">>> パッケージリストを更新し、必要なパッケージをインストールします..."
sudo apt update
sudo apt install -y \
    xorg \
    icewm \
    xinit \
    xfce4-terminal \
    firefox-esr \
    thunar \
    geany \
    fcitx5 \
    fcitx5-mozc \
    fcitx5-configtool \
    im-config \
    fonts-noto-cjk

# 2. 日本語入力 (fcitx5) の設定
echo ">>> 入力メソッドを fcitx5 に設定します..."
im-config -n fcitx5

# 3. ホームディレクトリの設定ファイル配置
echo ">>> ホームディレクトリの設定ファイルを配置します..."
mkdir -p "$HOME/.icewm"

# home/hito 配下のファイルを現在のユーザーのホームディレクトリにコピー
if [ -d "$SCRIPT_DIR/home/hito" ]; then
    cp -r "$SCRIPT_DIR/home/hito/." "$HOME/"
fi

# 実行権限の付与
[ -f "$HOME/.xinitrc" ] && chmod +x "$HOME/.xinitrc"
[ -f "$HOME/.icewm/startup" ] && chmod +x "$HOME/.icewm/startup"

# 4. システム設定ファイル (/etc) の配置
echo ">>> システム設定ファイルを配置します..."
if [ -f "$SCRIPT_DIR/etc/x11/xorg.conf.d/30-touchpad.conf" ]; then
    sudo mkdir -p /etc/X11/xorg.conf.d
    sudo cp "$SCRIPT_DIR/etc/x11/xorg.conf.d/30-touchpad.conf" /etc/X11/xorg.conf.d/
fi

if [ -f "$SCRIPT_DIR/etc/systemd/system/getty@tty1.service.d/override.conf" ]; then
    sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
    CURRENT_USER="$(id -un)"
    # override.conf 内の autologin ユーザー名を現在の実行ユーザーに置換して配置
    sed "s/--autologin [^ ]*/--autologin $CURRENT_USER/" \
        "$SCRIPT_DIR/etc/systemd/system/getty@tty1.service.d/override.conf" | \
        sudo tee /etc/systemd/system/getty@tty1.service.d/override.conf > /dev/null
    sudo systemctl daemon-reload
fi

echo "=== セットアップが完了しました ==="
echo "システムを再起動後、GUI起動時に fcitx5-configtool を実行して Mozc を追加してください。"
