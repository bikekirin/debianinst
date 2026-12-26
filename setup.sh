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
    i3-wm \
    i3status \
    dmenu \
    dex \
    xss-lock \
    i3lock \
    x11-xserver-utils \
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
    fonts-noto-cjk \
    fonts-noto-color-emoji \
    conky-all \
    neovim \
    xinput \
    curl \
    wget \
    gnupg \
    ca-certificates \
    zsh \
    zsh-autosuggestions \
    zsh-syntax-highlighting \
    zoxide \
    pipx \
    xdotool \
    x11-utils \
    lightdm \
    lightdm-gtk-greeter \
    accountsservice \
    upower \
    alacritty \
    fuzzel \
    waybar \
    swaylock \
    swayidle \
    xdg-desktop-portal-gtk

# WezTerm (stable) を公式APTリポジトリからインストール
echo ">>> WezTerm をインストールします..."
if ! command -v wezterm >/dev/null 2>&1; then
    curl -fsSL https://apt.fury.io/wez/gpg.key | sudo gpg --yes --dearmor -o /usr/share/keyrings/wezterm-fury.gpg
    printf '%s\n' 'Types: deb' 'URIs: https://apt.fury.io/wez/' 'Suites: *' 'Components: *' 'Signed-By: /usr/share/keyrings/wezterm-fury.gpg' | sudo tee /etc/apt/sources.list.d/wezterm.sources >/dev/null
    sudo chmod 644 /usr/share/keyrings/wezterm-fury.gpg
    sudo apt update
    sudo apt install -y wezterm
fi



# LightDMのログイン画面でユーザー名が最初から入るようにする
echo ">>> LightDMのユーザー表示を設定します..."
sudo mkdir -p /etc/lightdm/lightdm.conf.d
printf '[Seat:*]\ngreeter-hide-users=false\ngreeter-show-manual-login=false\n' | sudo tee /etc/lightdm/lightdm.conf.d/50-show-user.conf >/dev/null

# niri (Wayland) を Omakasui APTリポジトリからインストール
echo ">>> niri をインストールします..."
if ! command -v niri >/dev/null 2>&1; then
    wget -qO /tmp/omakasui-archive-keyring.deb "https://packages.omakasui.org/omakasui-archive-keyring/trixie.deb"
    sudo dpkg -i /tmp/omakasui-archive-keyring.deb
    sudo apt update
    sudo apt install -y niri xwayland-satellite xwayland
fi
# waybarはniri設定のspawn-at-startupで起動するため、systemdサービスはmask（disableだと戻ることがある）
systemctl --user mask waybar.service 2>/dev/null || true
# fcitx5のXDG autostartは repo の home/hito/.config/autostart/org.fcitx.Fcitx5.desktop を
# link-dotfiles.sh が配置する（niri等でも日本語入力できるように）

# i3-resurrect（セッション保存・復元）を pipx でインストール
echo ">>> i3-resurrect をインストールします..."
pipx install i3-resurrect || pipx upgrade i3-resurrect

# 2. 日本語入力 (fcitx5) の設定
echo ">>> 入力メソッドを fcitx5 に設定します..."
im-config -n fcitx5

# 3. ホームディレクトリの設定ファイル配置
echo ">>> ホームディレクトリの設定ファイルを配置します..."
mkdir -p "$HOME/.icewm"
mkdir -p "$HOME/.config"

# home/hito と .config/i3、.config/i3status を含む各項目を $HOME にリンク
if [ -x "$SCRIPT_DIR/link-dotfiles.sh" ]; then
    "$SCRIPT_DIR/link-dotfiles.sh"
fi

# 実行権限の付与
[ -f "$HOME/.xinitrc" ] && chmod +x "$HOME/.xinitrc"
[ -f "$HOME/.icewm/startup" ] && chmod +x "$HOME/.icewm/startup"
[ -f "$HOME/.config/autostart-scripts/fix-audio.sh" ] && chmod +x "$HOME/.config/autostart-scripts/fix-audio.sh"
[ -f "$HOME/.local/bin/natural-scroll.sh" ] && chmod +x "$HOME/.local/bin/natural-scroll.sh"
[ -f "$HOME/.local/bin/firefox-esr-light.sh" ] && chmod +x "$HOME/.local/bin/firefox-esr-light.sh"
[ -f "$HOME/.local/bin/session-save.sh" ] && chmod +x "$HOME/.local/bin/session-save.sh"
[ -f "$HOME/.local/bin/session-restore.sh" ] && chmod +x "$HOME/.local/bin/session-restore.sh"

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

# LightDMでセッション（i3/IceWM/niri）を切り替えるため、tty1自動ログインは配置しない
# 既存の自動ログインoverrideがあれば無効化する
if [ -f /etc/systemd/system/getty@tty1.service.d/override.conf ]; then
    sudo mv /etc/systemd/system/getty@tty1.service.d/override.conf /etc/systemd/system/getty@tty1.service.d/override.conf.bak
    sudo systemctl daemon-reload
fi

# 週1回の自動メンテナンス（キャッシュ掃除とapt更新）
echo ">>> 週次タイマーを設定します..."
# ユーザータイマー: link-dotfiles.sh が ~/.config/systemd をリポジトリへリンクするため、
# enable が作る wants シンボリックリンクで作業ツリーを汚さないよう実ディレクトリに置き直す
if [ -L "$HOME/.config/systemd" ]; then
    rm "$HOME/.config/systemd"
fi
mkdir -p "$HOME/.config/systemd/user"
cp "$SCRIPT_DIR/home/hito/.config/systemd/user/cache-clean.service" "$HOME/.config/systemd/user/"
cp "$SCRIPT_DIR/home/hito/.config/systemd/user/cache-clean.timer" "$HOME/.config/systemd/user/"
systemctl --user daemon-reload
systemctl --user enable --now cache-clean.timer
# システムタイマー: 月曜07:00に apt update && apt upgrade -y（裏で実行）
sudo cp "$SCRIPT_DIR/etc/systemd/system/apt-weekly.service" /etc/systemd/system/
sudo cp "$SCRIPT_DIR/etc/systemd/system/apt-weekly.timer" /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now apt-weekly.timer

echo "=== セットアップが完了しました ==="
echo "システムを再起動後、LightDMのログイン画面で i3 / IceWM / niri を選べます。"
echo "（※設定の変更や確認は fcitx5-configtool で行えます）"
