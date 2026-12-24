# Debian インストール・環境設定

lenovo14echromebook gen3をmrchromebookのスクリプトでfull rom化したものに、Debian13netinst の i3 + Fcitx5-Mozc による軽量デスクトップ環境を構築するための設定ファイル群およびセットアップ手順です。IceWM の設定も引き続き利用できます。

---

## 目次
- [環境の復元・クローン方法](#環境の復元クローン方法)
- [一括セットアップ（setup.sh）](#一括セットアップsetupsh)
- [手動での設定手順](#手動での設定手順)
  - [1. 必要なパッケージのインストール](#1-必要なパッケージのインストール)
  - [2. タッチパッドの設定](#2-タッチパッドの設定)
  - [3. 日本語環境（Fcitx5-Mozc）の設定](#3-日本語環境fcitx5-mozcの設定)
  - [4. tty1 自動ログインの設定](#4-tty1-自動ログインの設定)
  - [5. startx の自動実行設定](#5-startx-の自動実行設定)
  - [6. IceWM 起動時の自動起動設定（IceWM 利用時）](#6-icewm-起動時の自動起動設定icewm-利用時)
  - [7. デスクトップ・各種アプリの設定（.config）の配置](#7-デスクトップ各種アプリの設定configの配置)
  - [8. Mozc の確認・有効化](#8-mozc-の確認有効化)
- [日常の運用（Git による設定管理）](#日常の運用git-による設定管理)
  - [基本のワークフロー（設定変更と push）](#基本のワークフロー設定変更と-push)
  - [新しいアプリ設定を .config 管理対象に追加したい場合](#新しいアプリ設定を-config-管理対象に追加したい場合)
  - [トラブルシューティング：push が拒否（rejected / fetch first）された場合](#トラブルシューティングpush-が拒否rejected--fetch-firstされた場合)

---

## 環境の復元・クローン方法

新しい環境や Debian を再インストールした後に本環境を復元する場合は、まず `git` をインストールしてリポジトリを取得します。

1. **git のインストール**
   ```sh
   sudo apt update && sudo apt install -y git
   ```

2. **リポジトリのクローンとディレクトリ移動**
   - HTTPS を利用する場合:
     ```sh
     git clone https://github.com/bikekirin/debianinst.git
     cd debianinst
     ```
   - SSH 鍵を設定済みの場合:
     ```sh
     git clone git@github.com:bikekirin/debianinst.git
     cd debianinst
     ```

クローン完了後、続けて下記の「一括セットアップ」を実行するか、「手動での設定手順」に従って設定を行ってください。

---

## 一括セットアップ（setup.sh）

本リポジトリの設定やパッケージインストールを一括で自動適用するスクリプトです。

### 実行方法
ターミナルで以下のコマンドを実行します：
```sh
chmod +x setup.sh
./setup.sh
```

スクリプト実行により、パッケージのインストール、ホームディレクトリ設定（`.config`, `.icewm`, 各種 dotfiles）、システム設定が一括で配置されます。`.config/i3` は `~/.config/i3` にシンボリックリンクされ、`.xinitrc` から i3 を起動します。
スクリプト完了後は、システムの再起動（または再ログイン）を行ってください。日本語入力 (Mozc) も `.config/fcitx5` の設定により自動で有効になります。

---

## 手動での設定手順

### 1. 必要なパッケージのインストール
デスクトップ環境および利用する各種アプリケーションのパッケージをインストールします。
```sh
sudo apt update
sudo apt install -y \
    xorg icewm i3-wm i3status dmenu dex xss-lock i3lock x11-xserver-utils \
    xinit xfce4-terminal firefox-esr thunar geany \
    mousepad volumeicon-alsa pasystray network-manager-applet \
    xfce4-power-manager pulseaudio-utils \
    fcitx5 fcitx5-mozc fcitx5-configtool im-config fonts-noto-cjk \
    neovim xinput curl gnupg ca-certificates \
    zsh zsh-autosuggestions zsh-syntax-highlighting zoxide
```
※ `WezTerm`（安定版）は公式APTリポジトリから、`Neovim` はDebian公式リポジトリから、`setup.sh` でインストールされます。

### 2. タッチパッドの設定
タッチパッドのタップ操作やスクロール設定を反映します。

- 設定ファイル: `/etc/X11/xorg.conf.d/30-touchpad.conf`

リポジトリの設定ファイルを配置します：
```sh
sudo mkdir -p /etc/X11/xorg.conf.d
sudo cp etc/x11/xorg.conf.d/30-touchpad.conf /etc/X11/xorg.conf.d/
```

### 3. 日本語環境（Fcitx5-Mozc）の設定
日本語入力パッケージをインストールし、環境変数を設定します。

1. **パッケージのインストール**
   ```sh
   sudo apt install -y fcitx5 fcitx5-mozc fcitx5-configtool im-config fonts-noto-cjk
   ```

2. **インプットメソッドフレームワークの設定**
   ```sh
   im-config -n fcitx5
   ```

3. **環境変数および X 起動設定**
   - `~/.xprofile` に環境変数を設定（リポジトリの `home/hito/.xprofile` をコピー）:
     ```sh
     cp home/hito/.xprofile ~/.xprofile
     ```
     ※ 内容:
     ```sh
     export GTK_IM_MODULE=fcitx
     export QT_IM_MODULE=fcitx
     export XMODIFIERS=@im=fcitx
     ```

   - `~/.xinitrc` に IceWM 起動設定を配置（リポジトリの `home/hito/.xinitrc` をコピー）:
     ```sh
     cp home/hito/.xinitrc ~/.xinitrc
     chmod +x ~/.xinitrc
     ```
     ※ 内容:
     ```sh
     [ -f ~/.xprofile ] && . ~/.xprofile

     exec i3
     ```
     IceWM を利用する場合は `exec i3` を `exec icewm-session` に変更してください。

### 4. tty1 自動ログインの設定
PC 起動時に tty1 へ自動ログインするように設定します。

1. **ディレクトリ作成**
   ```sh
   sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
   ```

2. **設定ファイルの配置**
   `/etc/systemd/system/getty@tty1.service.d/override.conf` を作成（またはリポジトリからコピー）し、ユーザー名を自身の環境に合わせて修正します：
   ```ini
   [Service]
   ExecStart=
   ExecStart=-/sbin/agetty --autologin <ユーザー名> --noclear %I $TERM
   ```
   ※ リポジトリのファイルをコピーして利用する場合:
   ```sh
   sudo cp etc/systemd/system/getty@tty1.service.d/override.conf /etc/systemd/system/getty@tty1.service.d/
   # 必要に応じてユーザー名 (hito) をお使いのユーザー名に書き換えてください
   ```

3. **systemd 設定のリロード**
   ```sh
   sudo systemctl daemon-reload
   ```

### 5. startx の自動実行設定
ログイン時に X11 (`startx`) を自動起動するようシェルのプロファイルに追記します。

- **Bash を使用している場合 (`~/.bash_profile` または `~/.profile`)**:
  ```sh
  if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
      exec startx
  fi
  ```
- **Zsh を使用している場合 (`~/.zprofile`)**:
  ```zsh
  if [[ -z "$DISPLAY" && "$(tty)" == "/dev/tty1" ]]; then
    startx
  fi
  ```

### 6. IceWM 起動時の自動起動設定（IceWM 利用時）
IceWM を利用する場合は、起動時に Fcitx5 や各種アプレットを自動起動するための設定を行います。i3 利用時は `.config/i3/config` の `exec` 設定がこれらを起動します。

1. **ディレクトリ作成**
   ```sh
   mkdir -p ~/.icewm
   ```

2. **startup スクリプトの配置と権限付与**
   ```sh
   cp home/hito/.icewm/startup ~/.icewm/startup
   chmod +x ~/.icewm/startup
   ```
   ※ `~/.icewm/startup` では `fcitx5 -d &` などをバックグラウンド起動します。
   ※ Conky も `conky -d &` で自動起動します。アナログ時計（Lua/Cairo、`home/hito/.config/conky/clock.lua`）、英語カレンダー、伊丹市の天気（天気マーク表示に絵文字フォントが必要）を表示します。そのため `setup.sh` で `conky-all`（Lua/Cairo 対応版）と `fonts-noto-color-emoji` をインストールします。

### 7. デスクトップ・各種アプリの設定（.config）の配置
Geany、Thunar、Mousepad、Neovim、WezTerm、Fcitx5、WirePlumber、音量・電源管理などの設定ファイルを配置します。

本環境では、設定の二重管理や手動コピーの手間をなくし、**ホーム環境と Git リポジトリをリアルタイムに双方向連動させるため「シンボリックリンク方式」**を採用しています。`home/hito` 配下のファイル・ディレクトリと、`.config` 配下の各項目（`i3` を含む）を `$HOME` 側へリンクします。`.local` は全体をリンクせず、`.local/bin` 配下のスクリプトだけをリンクします。

#### シンボリックリンク運用の特徴
- **双方向の自動連動**: 実体は Git リポジトリ（`~/debianinst/home/hito/.config/`）にあり、`~/.config/` から各ディレクトリへシンボリックリンクを貼ります。どちら側で編集しても即座に反映されます。
- **Git リポジトリをクリーンに維持**: `~/.config` ディレクトリ丸ごとではなく、管理対象のアプリケーション単位でリンクを貼るため、ブラウザの一時ファイルやキャッシュ、セッションデータがリポジトリに入り込みません。
- **安全な自動退避**: リンク作成スクリプト（`link-dotfiles.sh`）は、既存の実体ファイル・ディレクトリを自動的に `/tmp/config_backup_YYYYMMDD_HHMMSS/` にバックアップしてからリンクを作成します。

#### 設定手順

1. **シンボリックリンクの作成**
   ```sh
   ./link-dotfiles.sh
   ```
   ※ `setup.sh` を実行した場合は、自動的に `./link-dotfiles.sh` が呼び出されます。

2. **スクリプトへの実行権限付与**
   音声プロファイル修復スクリプトに実行権限を付与します：
   ```sh
   chmod +x ~/.config/autostart-scripts/fix-audio.sh
   chmod +x ~/.local/bin/natural-scroll.sh
   chmod +x ~/.local/bin/firefox-esr-light.sh   # Firefox軽量設定（任意、一度Firefox起動後に実行）
   ```

3. **autostart のパス確認（任意）**
   `~/.config/autostart/fix-audio.desktop` 内のパスが `/home/hito/...` となっているため、ユーザー名が `hito` 以外の場合は自身のユーザー名または `$HOME` に合わせて調整してください。

#### 主な .config 管理対象
- `nvim/`: Neovim 設定（Lazy.nvim プラグイン構成・キーバインド）
- `i3/`: i3 ウィンドウマネージャの設定（キーバインド・自動起動アプリ）
- `i3status/`: i3 バーに表示する Wi-Fi、バッテリー、時刻の設定
- `wezterm/`: ターミナルエミュレータの外観（透過度・フォント等）・キーバインド設定
- `fcitx5/`: 日本語入力設定（デフォルトで Mozc を利用するプロファイル設定済み）
- `wireplumber/`: PipeWire/WirePlumber のオーディオプロファイル設定（ALSAカード設定等）
- `geany/`: 軽量IDE設定・ファイルタイプ定義・テンプレート
- `Thunar/`, `xfce4/`: ファイルマネージャのショートカット（accels）、カスタムアクション、隠しファイル表示設定
- `Mousepad/`: テキストエディタのキーボードショートカット設定
- `volumeicon/`: システムトレイの音量アイコン設定
- `autostart/`, `autostart-scripts/`: ログイン時にオーディオプロファイルを自動設定するスクリプト
- `mimeapps.list`: 既定のアプリケーション関連付け設定

### 8. Mozc の確認・有効化
`.config/fcitx5/profile` が配置されているため、通常は再起動後に自動で Mozc が有効になります。
もし動作しない場合や設定を変更したい場合は、以下を実行してください：
1. `startx` でデスクトップを起動します。
2. ターミナルを開き、以下を実行して設定画面を開きます：
   ```sh
   fcitx5-configtool
   ```
3. 「現在の入力メソッド」に **Mozc** が含まれていることを確認し、含まれていない場合は一覧から追加します。

---

## 日常の運用（Git による設定管理）

設定ファイルを変更した際は、リポジトリに反映して Git で管理します。

### 基本のワークフロー（設定変更と push）

`.config` 配下の各設定はシンボリックリンクになっているため、**普段通りエディタやアプリの設定画面から変更するだけで、自動的にリポジトリ側に変更が反映されます**。手動で `cp` する必要はありません。

1. **作業前にリモートの最新状態を取得する**  
   GitHub の Web 画面上や別環境で行った変更を取りこぼさないよう、作業前に pull する習慣をつけておきます。
   ```sh
   cd ~/debianinst
   git pull
   ```

2. **普段通り設定を編集・確認**
   - 例: Neovim や WezTerm の設定変更、GUI設定の調整などを行うと、リポジトリ内のファイルも即座に同一内容となります。

3. **差分確認とコミット・プッシュ**
   ```sh
   cd ~/debianinst

   # 変更差分を確認
   git status
   git diff

   # コミットとプッシュ
   git add .
   git commit -m "設定の更新内容"
   git push origin main
   ```
   ※ `home/hito` 配下のファイルはシンボリックリンクになっているため、ホーム直下のファイルを編集してもリポジトリ側に即座に反映されます。

### 新しいアプリ設定を .config 管理対象に追加したい場合

新しいアプリケーションの設定ディレクトリ（例: `~/.config/appname`）を Git 管理下に追加したい場合は、以下の手順で行います：

```sh
# 1. 実体をリポジトリ側のディレクトリへ移動
mv ~/.config/appname ~/debianinst/home/hito/.config/

# 2. リンク作成スクリプトを実行（シンボリックリンクが自動生成されます）
~/debianinst/link-dotfiles.sh

# 3. Git に追加してコミット
cd ~/debianinst
git add home/hito/.config/appname
git commit -m "add: appname config"
git push origin main
```

### トラブルシューティング：push が拒否（rejected / fetch first）された場合

GitHub の Web 上で `.gitignore` や `README.md` などを編集・追加した直後などに、ローカルの変更を push しようとすると以下のようなエラーが発生することがあります。

```text
! [rejected]        main -> main (fetch first)
error: failed to push some refs to '...'
hint: Updates were rejected because the remote contains work that you do not have locally.
```

これは「リモート側にローカルが知らない変更がある」という警告です。以下の手順でリモートの変更を取り込み（リベース）、再度 push します。

```sh
# 1. リモートの変更を取り込んでローカルコミットを乗せ直す
git pull --rebase origin main

# 2. 再度 push する
git push origin main
```

## セッション保存・復元（i3-resurrect）

電源を切る前に `Mod+Shift+s` を押すと、全ワークスペース（1〜10）の配置と開いているアプリが保存されます。次回起動時は自動で前回の配置が復元されます（保存が無い初回は Firefox と WezTerm が開きます）。

- 復元できるのはアプリと配置までです。Firefox のタブは Firefox 自身のセッション復元、編集中ファイルの中身は各アプリ側の保存が必要です。
- 保存先は `~/.i3/i3-resurrect/session/` です。

## niri + LightDM（セッション切り替え）

LightDM のログイン画面で **i3 / IceWM / niri** を切り替えられます（セッション選択は画面上部のパネルアイコンから）。

- niri は Debian 13 公式に無いため、Omakasui APT リポジトリからインストールします（`setup.sh` が自動で行います）。
- 設定は `home/hito/.config/niri/config.kdl`。Mod キーは Chromebook の検索キー（ランチャーキー）です。
- タッチパッドのスクロール向きは `touchpad` ブロックの `natural-scroll` を無効化して調整済みです。
- waybar は niri 設定の `spawn-at-startup` で起動します。systemd の `waybar.service` が有効だとバーが2段になるため `mask` 済みです（`disable` だと戻ることがありました）。
- 日本語入力（fcitx5）は XDG autostart（`~/.config/autostart/org.fcitx.Fcitx5.desktop`）で起動します。
- LightDM と競合するため、tty1 自動ログインと `.zprofile` の `startx` は無効化しています。戻す場合は `override.conf.bak` を戻し、`.zprofile` の `# startx` のコメントを外してください。
- niri には i3-resurrect 相当のセッション保存・復元はありません。
- ログイン画面でユーザー名が最初から入るよう、`setup.sh` が `/etc/lightdm/lightdm.conf.d/50-show-user.conf`（greeter-hide-users=false）を配置します。accountsservice も合わせてインストールします。
- waybar の電源ボタン用に、niri 設定の `environment` で PATH に `/usr/sbin` を追加しています。
