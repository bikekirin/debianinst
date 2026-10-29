# Debian インストール・環境設定

lenovo14echromebook gen3をmrchromebookのスクリプトでfull rom化したものに、Debian13netinst　IceWM + Fcitx5-Mozc による軽量デスクトップ環境を構築するための設定ファイル群およびセットアップ手順です。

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
  - [6. IceWM 起動時の自動起動設定](#6-icewm-起動時の自動起動設定)
  - [7. Mozc の有効化](#7-mozc-の有効化)
- [日常の運用（Git による設定管理）](#日常の運用git-による設定管理)
  - [基本のワークフロー（変更と push）](#基本のワークフロー変更と-push)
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

スクリプト完了後は、システムの再起動（または再ログイン）を行い、X11 起動後にターミナルで `fcitx5-configtool` を実行して Mozc を入力メソッドに追加してください。

---

## 手動での設定手順

### 1. 必要なパッケージのインストール
デスクトップ環境の基本パッケージをインストールします。
```sh
sudo apt update
sudo apt install -y xorg icewm xinit xfce4-terminal firefox-esr thunar geany
```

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

     exec icewm-session
     ```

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

### 6. IceWM 起動時のアプリケーション自動起動
IceWM 起動時に Fcitx5 や各種アプレットを自動起動するための設定を行います。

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

### 7. Mozc の有効化
1. `startx` でデスクトップを起動します。
2. ターミナルを開き、以下を実行して設定画面を開きます：
   ```sh
   fcitx5-configtool
   ```
3. 「現在の入力メソッド」に **Mozc** が含まれていることを確認し、含まれていない場合は一覧から追加します。

---

## 日常の運用（Git による設定管理）

設定ファイルを変更した際は、リポジトリに反映して Git で管理します。

### 基本のワークフロー（変更と push）

1. **作業前にリモートの最新状態を取得する**  
   GitHub の Web 画面上や別環境で行った変更を取りこぼさないよう、作業前に pull する習慣をつけておきます。
   ```sh
   cd ~/debianinst
   git pull
   ```

2. **変更した設定ファイルをリポジトリディレクトリへコピー**
   ```sh
   cp ~/.zshrc home/hito/
   cp ~/.icewm/startup home/hito/.icewm/
   ```

3. **差分確認とコミット・プッシュ**
   ```sh
   git status
   git diff
   git add .
   git commit -m "設定の更新内容"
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
