#!/bin/bash
set -e

PLUGIN_NAME="wp-google-login"
DIST_DIR="dist"
BUILD_DIR="${PLUGIN_NAME}_build"
ZIP_FILE="${PLUGIN_NAME}.zip"

# 配布物に入れるファイル(ここに無いものは入れない。CIの作業ファイルや
# DOCKER_ENV・ログ・*.bak が紛れ込まないよう、許可リストで指定する)
INCLUDE_FILES=(
  "wp-google-login.php"
  "composer.json"
  "LICENSE"
  "README.md"
)

# クリーンアップ
echo "[build] Cleaning up..."
rm -rf "$BUILD_DIR" "$DIST_DIR/$ZIP_FILE"

# ビルド用ディレクトリ作成
echo "[build] Preparing build directory..."
mkdir -p "$BUILD_DIR"

# 必要ファイルだけをコピー
echo "[build] Copying files..."
for f in "${INCLUDE_FILES[@]}"; do
  cp "$f" "$BUILD_DIR/"
done

# 依存ライブラリをインストール(lock を持たないので、その時点の最新の修正版が入る)
echo "[build] Installing composer dependencies..."
composer update --no-dev --optimize-autoloader --no-interaction --working-dir="$BUILD_DIR"

# 既知の脆弱性が残っていたらビルドを止める
echo "[build] Auditing dependencies..."
composer audit --no-dev --locked --no-interaction --working-dir="$BUILD_DIR"

# lock は配布物に含めない(公開URLから依存の版が読めてしまうため)
rm -f "$BUILD_DIR/composer.lock"

# distディレクトリ作成
echo "[build] Creating dist directory..."
mkdir -p "$DIST_DIR"

# ZIP化
echo "[build] Creating zip..."
cd "$BUILD_DIR"
zip -qr "../$DIST_DIR/$ZIP_FILE" .
cd ..

# クリーンアップ
echo "[build] Cleaning up build directory..."
rm -rf "$BUILD_DIR"

echo "[build] Done! => $DIST_DIR/$ZIP_FILE"
