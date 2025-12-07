#!/data/data/com.termux/files/usr/bin/bash

# ビルド後にDownloadsフォルダを開く

set -e

echo "🔨 Building APK..."
gradle assembleDebug

echo "📦 Copying to Downloads..."
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/app-debug.apk

echo "✅ Build complete!"
echo ""
echo "📱 Opening Downloads folder..."

# Downloadsフォルダをファイルマネージャーで開く
am start -a android.intent.action.VIEW -d "file:///storage/emulated/0/Download" -t "resource/folder"

# 通知も出す
termux-notification --title "APK Build Complete" --content "Tap to open Downloads folder" --action "am start -a android.intent.action.VIEW -d file:///storage/emulated/0/Download"

echo ""
echo "💡 ファイルマネージャーでapp-debug.apkをタップしてインストールしてください"
