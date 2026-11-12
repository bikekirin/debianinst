#!/bin/bash
set -e

# スクリプトが置かれているディレクトリ（リポジトリのルート）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_CONFIG="$SCRIPT_DIR/home/hito/.config"
TARGET_CONFIG="$HOME/.config"

echo "=== .config のシンボリックリンク設定を開始します ==="

mkdir -p "$TARGET_CONFIG"

# バックアップディレクトリの作成
BACKUP_DIR="/tmp/config_backup_$(date +%Y%m%d_%H%M%S)"
echo ">>> 現在の設定を念のため $BACKUP_DIR に退避します..."
mkdir -p "$BACKUP_DIR"

for item in "$REPO_CONFIG"/*; do
    [ -e "$item" ] || continue
    name="$(basename "$item")"
    target="$TARGET_CONFIG/$name"

    # 既に同一のシンボリックリンクになっているか確認
    if [ -L "$target" ] && [ "$(readlink -f "$target")" = "$(readlink -f "$item")" ]; then
        echo "  [OK] $name は既に正しくリンクされています"
        continue
    fi

    # 実体が存在する場合はバックアップへ退避
    if [ -e "$target" ] || [ -L "$target" ]; then
        echo "  [退避] 既存の $name をバックアップに退避します"
        mv "$target" "$BACKUP_DIR/"
    fi

    echo "  [リンク] $name -> $item"
    ln -s "$item" "$target"
done

echo "=== シンボリックリンクの設定が完了しました ==="
