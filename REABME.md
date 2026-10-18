# debianインストール
1. 必要なパッケージのインストール
```zsh
sudo apt update
sudo apt install xorg icewm xinit　xfce4-terminal firefox-esr thunar geany 
```
設定ファイル　~/.xinitrc-

```zsh
startx
```
でicewmを起動

2. タッチパッドの設定
設定ファイル /etc/X11/xorg.conf.d/40-touchpad.conf

3. Fcitx5-Mozc設定
パッケージインストール
```zsh
sudo apt install fcitx5 fcitx5-mozc fcitx5-configtool im-config fonts-noto-cjk
```
インプットメソッドフレームワークの設定
```zsh
im-config -n fcitx5
```
環境変数の設定
設定ファイル /.xinitrc
実行権限の付与
.xinitrcファイルは実行可能なスクリプトである必要があるため、以下のコマンドで実行権限を付与します。
```zsh
chmod +x ~/.xinitrc
```
4. 自動ログイン
```zsh
sudo mkdir -p /etc/systemd/system/getty@tty1.service.d
```
設定ファイル /etc/systemd/system/getty@tty1.service.d/override.conf
systemd設定のリロード
設定ファイルを変更した後は、systemdに設定をリロードさせ、変更を適用します。
```zsh
sudo systemctl daemon-reload
```
5. startxの自動実行設定
設定ファイル~/.bash_profile　~/.profile
```zsh
mkdir -p ~/.icewm
```



6. IceWM起動時のアプリケーション自動起動
.icewmディレクトリの作成
まだ存在しない場合は、.icewmディレクトリを作成します。
```zsh
mkdir -p ~/.icewm
```
設定ファイル ~/.icewm/startup
```zsh
chmod +x ~/.icewm/startup
```



7. Mozcの有効化
```zsh
fcitx5-configtool
```
8. 日々の作業git



9. 再インストール時の作業




