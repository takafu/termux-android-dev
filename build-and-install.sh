#!/data/data/com.termux/files/usr/bin/bash

# Androidアプリのビルドとインストールを自動化

set -e

echo "🔨 Building APK..."
gradle assembleDebug

echo "📦 Copying to Downloads..."
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/app-debug.apk

echo "📱 Opening installer..."
termux-open ~/storage/downloads/app-debug.apk

echo ""
echo "✅ パッケージインストーラーが開きました"
echo "   画面でインストールボタンをタップしてください"
