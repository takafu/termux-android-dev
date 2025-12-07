#!/data/data/com.termux/files/usr/bin/bash

# 実用的な開発フロー：ビルド→通知→Downloadsフォルダ自動オープン

set -e

echo "🔨 Building APK..."
gradle assembleDebug

# タイムスタンプ付きファイル名
TIMESTAMP=$(date +%H%M%S)
APK_NAME="app-debug-$TIMESTAMP.apk"

echo "📦 Copying to Downloads as $APK_NAME..."
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/"$APK_NAME"

echo "📱 Opening Downloads folder..."
am start -a android.intent.action.VIEW -d "file:///storage/emulated/0/Download" -t "resource/folder"

# 通知を出す
termux-notification \
  --title "✅ Build Complete" \
  --content "Tap $APK_NAME to install" \
  --priority high \
  --sound

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ ビルド完了！"
echo "📂 ファイル: $APK_NAME"
echo "👆 Downloadsフォルダが開きました"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "💡 インストール後、アプリを起動するには："
echo "   am start -n com.example.test/.MainActivity"
