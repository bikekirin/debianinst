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
    mousepad \
    volumeicon-alsa \
    pasystray \
    network-manager-applet \
    xfce4-power-manager \
    pulseaudio-utils \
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
mkdir -p "$HOME/.config"

# home/hito 配下のファイルを現在のユーザーのホームディレクトリにコピー（.config 除外）
if [ -d "$SCRIPT_DIR/home/hito" ]; then
    for file in "$SCRIPT_DIR/home/hito"/.[!.]* "$SCRIPT_DIR/home/hito"/*; do
        [ -e "$file" ] || continue
        [ "$(basename "$file")" = ".config" ] && continue
        cp -r "$file" "$HOME/"
    done
fi

# .config 配下はシンボリックリンクとして配置
if [ -x "$SCRIPT_DIR/link-dotfiles.sh" ]; then
    "$SCRIPT_DIR/link-dotfiles.sh"
elif [ -d "$SCRIPT_DIR/home/hito/.config" ]; then
    cp -r "$SCRIPT_DIR/home/hito/.config/." "$HOME/.config/"
fi

# 実行権限の付与
[ -f "$HOME/.xinitrc" ] && chmod +x "$HOME/.xinitrc"
[ -f "$HOME/.icewm/startup" ] && chmod +x "$HOME/.icewm/startup"
[ -f "$HOME/.config/autostart-scripts/fix-audio.sh" ] && chmod +x "$HOME/.config/autostart-scripts/fix-audio.sh"

# autostart のパスを実行ユーザーのホームディレクトリに調整
if [ -f "$HOME/.config/autostart/fix-audio.desktop" ]; then
    sed -i "s|/home/hito|$HOME|g" "$HOME/.config/autostart/fix-audio.desktop"
fi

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
echo "システムを再起動後、GUI起動時に日本語入力 (Mozc) が自動的に有効になります。"
echo "（※設定の変更や確認は fcitx5-configtool で行えます）"
