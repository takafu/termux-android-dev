#!/data/data/com.termux/files/usr/bin/bash
# ワンコマンドインストール

gradle assembleDebug && \
~/install-apk.sh app/build/outputs/apk/debug/app-debug.apk
