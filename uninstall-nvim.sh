#!/usr/bin/env zsh

echo "⚠️ Neovim本体(Homebrew)と関連ファイル（プラグイン、設定、キャッシュ）をすべて削除します。"
echo "この操作は元に戻せません。"

# -q オプションを使わずに標準的な入力を受け付ける
print -n "本当に実行しますか？ [y/N]: "
read answer

# 入力が y または Y でない場合はキャンセル
if [[ "$answer" != "y" && "$answer" != "Y" ]]; then
    echo "\nキャンセルしました。"
    exit 0
fi
echo "\n"

echo "🗑️ 関連ディレクトリを削除中..."

TARGET_DIRS=(
    "$HOME/.config/nvim"      # 設定ファイル
    "$HOME/.local/share/nvim" # プラグインデータ
    "$HOME/.local/state/nvim" # 状態ファイル
    "$HOME/.cache/nvim"       # キャッシュ
)

for dir in $TARGET_DIRS; do
    if [[ -d $dir ]]; then
        rm -rf "$dir"
        echo "  ✓ 削除完了: $dir"
    else
        echo "  - スキップ (存在しません): $dir"
    fi
done

echo "\n🗑️ Homebrew経由でNeovim本体をアンインストールします..."

if command -v brew &> /dev/null; then
    brew uninstall neovim
    echo "  ✓ Neovimのアンインストールを実行しました。"
else
    echo "  ⚠️ Homebrewコマンドが見つかりません。パスが通っているか確認してください。"
fi

echo "\n✨ すべてのクリーンアッププロセスが完了しました！"
