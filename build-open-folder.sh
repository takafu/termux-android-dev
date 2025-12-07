#!/data/data/com.termux/files/usr/bin/bash

# ビルド後、Downloadsフォルダを開く（最も確実な方法）

set -e

echo "🔨 Building APK..."
gradle assembleDebug

APK_NAME="app-debug-$(date +%Y%m%d-%H%M%S).apk"

echo "📦 Copying to Downloads as $APK_NAME..."
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/"$APK_NAME"

echo "📱 Opening Downloads folder..."
am start -a android.intent.action.VIEW -d "file:///storage/emulated/0/Download" -t "resource/folder"

echo ""
echo "✅ Build complete!"
echo "📂 ファイル名: $APK_NAME"
echo "👆 Downloadsフォルダでファイルをタップしてインストールしてください"
