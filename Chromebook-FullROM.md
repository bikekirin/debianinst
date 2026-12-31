# Lenovo 14e Chromebook Gen 3 (PUJJOTEEN) レガシーモード → UEFI Full ROM 化 手順まとめ

## 0. 機種情報

| 項目 | 内容 |
|---|---|
| 機種 | Lenovo 14e Chromebook Gen 3 |
| ボード名 | PUJJOTEEN |
| HWID | `PUJJOTEEN-JQII ...` |
| プラットフォーム | Intel Alder Lake-N (Nissa) |
| セキュリティチップ | **Ti50** (GSC) |
| 作業前のFw Type | Stock ChromeOS w/RW_LEGACY |
| 作業後のFw Type | Full ROM / UEFI (MrChromebox) |

### 全体の流れ

1. データのバックアップ
2. ChromeOSを復元できる状態にする(必要な場合のみ)
3. ChromeOS(開発者モード)のVT2シェルに入る
4. CCDを Open にする
5. SuzyQable でハードウェアWPを永続的に解除し、RO検証も無効化する
6. MrChromebox の `firmware-util.sh` で UEFI Full ROM を書き込む
7. 再起動し、UEFIメニューからUSBでOSを再インストールする

### 重要な前提

- Full ROM 化後は、レガシーモード時代の Debian はそのままでは起動しない。**OSは再インストール前提**。
- Ti50搭載機は **筐体の分解は不要**。WP解除はソフトウェアとSuzyQableで行う。
- **gsctool は ChromeOS 上でのみ動作する**(Debianなど通常のLinuxでは使えない)。
- 純正ファームウェアのバックアップは必ず取り、PC・クラウドなど別の場所にも保管する。

---

## 1. 事前準備

### 1-1. データのバックアップ

Debian側の設定ファイル(例: `~/.config/pulse/default.pa`、`~/.config/autostart-scripts/fix-audio.sh`)を外部に退避する。Full ROM化後はOS再インストールになるため、現在の環境は消える前提で考える。

### 1-2. 必要なもの

- SuzyQable(CCD用デバッグケーブル)
- ChromeOSリカバリUSB(ChromeOSが起動できない場合)
- 純正ファームウェアのバックアップ保存用USBメモリ
- 最終的にインストールするOSのインストーラーUSB
- インターネット接続(Wi-Fi)

---

## 2. ChromeOSが内蔵ディスクから起動できない場合

### 症状

開発者モード画面で Ctrl+D を押すと次のエラーが出た。

> 内部ディスクからの起動中にエラーが発生しました。詳しくはファームウェアのログをご覧ください。

### 原因

レガシーモードでDebianを内蔵ディスクにインストールした際、ChromeOSのパーティションが上書き・破損していたと考えられる。この状態では ChromeOS が起動せず、VT2シェルも使えない(gsctoolが実行できない)。

### 対処: ChromeOSリカバリUSBで復元

Debian上で、Google公式の `linux_recovery.sh` を使ってリカバリUSBを作成できる(別PCは不要)。

```bash
curl -O https://dl.google.com/dl/edgedl/chromeos/recovery/linux_recovery.sh
chmod +x linux_recovery.sh
sudo bash linux_recovery.sh
```

- モデル名を聞かれたら `PUJJOTEEN` と入力する。
- 候補が複数出たら、stable-channel で最新のものを選ぶ。
- 書き込み先USBデバイスは `lsblk` で事前に確認してから選ぶ(誤って内蔵ディスクを選ばないこと)。

作成したUSBを挿し、開発者モード画面の「**外部ディスクから起動**」を選ぶか、リカバリモード(Esc + 更新キー + 電源)で起動して、ChromeOSを内蔵ディスクに復元する。復元後は「OS認証はオフです」の画面で再度 **Ctrl+D** を押し、開発者モードを再有効化する。

---

## 3. ChromeOS の VT2 シェルに入る

1. ChromeOSのログイン画面まで進める(開発者モード)。
2. **Ctrl+Alt+F2**(更新キーはF2相当)で VT2 に切り替える。
3. ユーザー名 `chronos` でログインする(パスワードなし)。
4. GUIに戻るときは Ctrl+Alt+F1(環境によってはF3)。

---

## 4. CCD を Open にする

```bash
sudo gsctool -a -o
```

- 「Press PP button now!」と表示されたら **電源ボタンを押す**。
- 「Another press will be required!」と表示されたら**押さずに待つ**。
- これを数回繰り返す(最大5分程度)。
- 成功すると自動で再起動し、Verified Boot に戻る(想定どおりの動作)。
- 再起動後、もう一度**開発者モードを有効化**し、ログイン画面から VT2 に入り直す。

### 状態確認

```bash
sudo gsctool -a -I
```

`State: Opened` になっていればOK。

---

## 5. SuzyQable でWPを永続的に解除する

### 5-1. SuzyQable を接続して認識を確認

SuzyQable を接続し、次を確認する。

```bash
lsusb
ls /dev/ttyUSB*
```

- `lsusb` に `18d1:504a Google Inc. Ti50` が表示されればデバイスは認識されている。
- `ttyUSB*` が出ない場合は、まず USB-C のコネクタを抜き差しする。
- それでも出ない場合の確認と、ドライバの手動バインド:

```bash
sudo modprobe usbserial vendor=0x18d1 product=0x504a
sudo dmesg | grep -i usb
```

- ポートの向き・別のUSB-Cポートも試す。
- **デバイス名は大文字小文字を区別する**。`ttyusb*` ではなく `ttyUSB*`。
- 今回は抜き差し後に `ttyUSB0`〜`ttyUSB3` が出現した。GSCコンソールは `ttyUSB0` を使用した。

### 5-2. WP解除コマンドを送信

```bash
sudo sh -c 'echo "wp disable" > /dev/ttyUSB0'
sudo sh -c 'echo "wp disable atboot" > /dev/ttyUSB0'
sudo sh -c 'echo "ccd reset factory" > /dev/ttyUSB0'
```

- 画面に応答は返らない(一方向に送信しているだけ)。
- **`factory` のスペルに注意**。今回、一度 `fsctory` と誤入力して `AllowUnverifiedRo` が `Never` のままになった。
- `ccd reset factory` により、`AllowUnverifiedRo` を含むCCDフラグがすべて Always になる(Ti50のRO検証無効化も同時に行われる)。

### 5-3. 設定の確認

```bash
sudo gsctool -a -w
sudo gsctool -a -I
sudo crossystem wpsw_cur
```

期待する結果:

- `Flash WP: forced disabled`
- `at boot: forced disabled`
- `AllowUnverifiedRo` が `Always`
- `Capabilities are modified.`
- `wpsw_cur` が `0`

> `crossystem` は `sudo` を付けないと `/dev/gpiochip0` の権限エラーになる。

### 5-4. SuzyQable を抜く

`wp disable atboot` と `ccd reset factory` で設定が永続化されるため、確認後は SuzyQable を抜いてよい。

---

## 6. (参考) SuzyQable を使わない場合

Ti50機では、ChromeOS上のコマンドだけでもWPを解除できる。ただしこの解除は **GSCが再起動するまで**しか有効でなく、電源を切ると最初からやり直しになる。

```bash
sudo gsctool -a -o                         # CCD Open(PP操作あり)
sudo gsctool -a -I AllowUnverifiedRo:always   # RO検証の無効化(電源ボタンで承認)
sudo gsctool -a -w disable                 # WP解除(電源ボタンで承認)
```

- `AllowUnverifiedRo` を設定せずに Full ROM を書き込むと、Ti50のRO検証に失敗して起動不能になる恐れがある。
- 設定後は**電源を切らずに**そのまま次の手順(Full ROM書き込み)まで進める。

---

## 7. ネットワークの確認

`firmware-util.sh` の取得にはネットワークが必要。

```bash
ping -c 3 8.8.8.8
```

- `Network is unreachable` → Wi-Fi未接続。GUI(ログイン画面)でWi-Fiに接続してから VT2 に戻る。
- `ping 8.8.8.8` が通るのに `Could not resolve host` → **URLのタイプミス**を疑う。正しいドメインは **`mrchromebox.tech`**(先頭の `mr` が必要。`chromebox.tech` ではない)。

---

## 8. Full ROM(UEFI)ファームウェアの書き込み

```bash
curl -LOf https://mrchromebox.tech/firmware-util.sh && sudo bash firmware-util.sh
```

### 8-1. 最初のメニュー

スクリプトが機種情報を表示する(今回の例: `Device: Lenovo 14e Chromebook Gen 3 CB 5`、`Fw Type: Stock ChromeOS w/RW_LEGACY`、`Fw WP: Disabled`)。

```
1) Install/Update RW_LEGACY Firmware
2) Install/Update UEFI (Full ROM) Firmware
3) Set Boot Options (GBB flags)
4) Set Hardware ID (HWID)
5) Backup Current Firmware
```

**`2`** を入力して Enter。

### 8-2. 純正ファームウェアのバックアップ

- 「Create backup now? [Y/n]」で **Y**。
- USBメモリを挿して、保存先デバイスの番号を選ぶ。
- `stock-firmware-PUJJOTEEN-YYYYMMDD.rom` のようなファイルが保存される。
- 「Remove the USB stick and press [Enter]」と表示されたら、USBを抜く前に **Mac・クラウド(OneDrive など)にもコピーして**から Enter を押す。
- このバックアップは、純正ファームウェアに戻す(復元する)場合や、VPD/HWIDを復旧する場合に必要になる。

### 8-3. 書き込み完了と再起動

書き込みが終わると、メニューの表示が次のように変わる。

```
Fw Type: Full ROM / UEFI (pending reboot)
```

この時点で書き込みは完了している。メニューの `R` を入力して再起動する。

```
R
```

> 書き込み中は**絶対に電源を切らない**こと。

---

## 9. 再起動後: USBからOSをインストール

1. OSインストーラーのUSBメモリを挿す。
2. 電源を入れ、ロゴが表示されている間に **Esc** を連打して UEFI メニューに入る。
3. **Boot Manager** を選んで Enter。
4. 一覧から USB メモリを選んで Enter。
5. インストーラーが起動したら、通常どおりOS(Debianなど)をインストールする。

### うまく起動しない場合

- Boot Manager にUSBが出ない場合は、Setup のトップに戻り、Boot Maintenance Manager などの項目にUSB関連設定がないか確認する。
- Secure Boot が有効だとインストーラーが起動しないことがある。その場合は Setup 内で無効化する。

---

## 10. 発生した問題と対処のまとめ

| 症状 | 原因 | 対処 |
|---|---|---|
| Ctrl+Dで「内部ディスクからの起動中にエラー」 | ChromeOSパーティションが破損・上書き | リカバリUSBでChromeOSを復元 |
| `gsctool` を Debian から実行したい | gsctool は ChromeOS専用 | ChromeOS(VT2)上で実行 |
| `ls /dev/ttyUSB*` が出ない | USBシリアルドライバが未バインド/列挙のタイミング | `modprobe usbserial vendor=0x18d1 product=0x504a` 後に SuzyQable を抜き差し |
| `ls /dev/ttyusb*` で見つからない | 小文字で入力した | `ttyUSB*`(大文字) |
| `AllowUnverifiedRo` が `Never` のまま | `ccd reset factory` を `fsctory` と誤入力 | 正しいスペルで再実行 |
| `at boot: forced enabled` のまま | `wp disable atboot` が反映されていなかった | `wp disable atboot` と `ccd reset factory` を再送信 |
| `crossystem` で `Unable to open /dev/gpiochip0` | 権限不足 | `sudo crossystem wpsw_cur` |
| `curl: Network is unreachable` | Wi-Fi未接続 | GUIでWi-Fiに接続 |
| `curl: Could not resolve host` | URLが `chromebox.tech` になっていた | `mrchromebox.tech` に修正 |

---

## 11. 元に戻したい場合

`firmware-util.sh` のメニューに **Restore Stock ChromeOS Firmware** がある。

- 取得済みの純正ファームウェアバックアップを使って復元できる。
- Full ROM 化後は、メニューに `Rollback to Previous UEFI Release`、`Clear UEFI NVRAM` などの項目も表示される。
