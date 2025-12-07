#!/data/data/com.termux/files/usr/bin/bash

# xdg-openを使ったビルド&インストール

set -e

echo "🔨 Building APK..."
gradle assembleDebug

echo "📦 Copying to Downloads..."
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/app-debug.apk

echo "📱 Opening installer with xdg-open..."
xdg-open ~/storage/downloads/app-debug.apk

echo ""
echo "✅ パッケージインストーラーが開きました"
echo "   画面でインストールボタンをタップしてください"
