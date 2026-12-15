#!/bin/bash
set -e

# スクリプトが置かれているディレクトリ（リポジトリのルート）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_HOME="$SCRIPT_DIR/home/hito"
REPO_CONFIG="$SCRIPT_DIR/home/hito/.config"
TARGET_CONFIG="$HOME/.config"
TARGET_HOME="$HOME"

BACKUP_DIR="/tmp/config_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

link_item() {
    local item="$1"
    local target="$2"
    local name
    name="$(basename "$item")"

    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$item")" ]; then
        echo "  [OK] $name は既に正しくリンクされています"
        return
    fi

    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "  [退避] 既存の $name を $BACKUP_DIR に退避します"
        mv "$target" "$BACKUP_DIR/"
    fi

    echo "  [リンク] $target -> $item"
    ln -s "$item" "$target"
}

echo "=== ホームディレクトリのシンボリックリンク設定を開始します ==="
echo ">>> 現在の設定を念のため $BACKUP_DIR に退避します..."
mkdir -p "$TARGET_HOME"

# .config を除く home/hito 配下のファイルを、すべて $HOME にリンクします。
for item in "$REPO_HOME"/.[!.]* "$REPO_HOME"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    [ "$name" = ".config" ] && continue
    [ "$name" = ".local" ] && continue
    link_item "$item" "$TARGET_HOME/$name"
done

echo "=== .config のシンボリックリンク設定を開始します ==="
mkdir -p "$TARGET_CONFIG"

for item in "$REPO_CONFIG"/.[!.]* "$REPO_CONFIG"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    link_item "$item" "$TARGET_CONFIG/$name"
done

echo "=== .local/bin のシンボリックリンク設定を開始します ==="
mkdir -p "$TARGET_HOME/.local/bin"
for item in "$REPO_HOME/.local/bin"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    link_item "$item" "$TARGET_HOME/.local/bin/$name"
done

echo "=== シンボリックリンクの設定が完了しました ==="
