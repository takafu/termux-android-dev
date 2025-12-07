# Termux Android開発環境構築ガイド

このガイドでは、Termux内で完全なAndroidアプリ開発環境を構築する手順を説明します。

## 目次

1. [環境要件](#環境要件)
2. [基本ツールのインストール](#基本ツールのインストール)
3. [Android SDK のセットアップ](#android-sdk-のセットアップ)
4. [ワイヤレスADBのセットアップ](#ワイヤレスadbのセットアップ)
5. [動作確認](#動作確認)

## 環境要件

- **Android**: 11以上（ワイヤレスADB用）
- **Termux**: 最新版
- **ストレージ空き容量**: 約2GB以上
- **RAM**: 4GB以上推奨
- **初回セットアップ用**: PC + USBケーブル

## 基本ツールのインストール

### 1. Termuxパッケージの更新

```bash
pkg update && pkg upgrade -y
```

### 2. 必要なパッケージのインストール

```bash
pkg install -y \
  openjdk-17 \
  openjdk-21 \
  kotlin \
  gradle \
  git \
  wget \
  unzip \
  aapt \
  aapt2 \
  dx \
  ecj \
  android-tools
```

**インストール内容:**
- `openjdk-17` - Android開発用Java (必須)
- `openjdk-21` - Gradle用Java
- `kotlin` - Kotlinコンパイラ
- `gradle` - ビルドツール
- `aapt`, `aapt2` - Android Asset Packaging Tool
- `android-tools` - adb, fastboot等

**所要時間**: 約5-10分
**ディスク使用量**: 約1GB

## Android SDK のセットアップ

### 1. SDKディレクトリの作成

```bash
mkdir -p ~/android-sdk
cd ~/android-sdk
```

### 2. Command Line Toolsのダウンロード

```bash
wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip commandlinetools-linux-11076708_latest.zip
```

### 3. ディレクトリ構造の整理

```bash
mkdir -p cmdline-tools/latest
mv cmdline-tools/{bin,lib,source.properties,NOTICE.txt} cmdline-tools/latest/
```

### 4. 環境変数の設定

```bash
cat >> ~/.bashrc << 'EOF'

# Android SDK
export ANDROID_HOME=~/android-sdk
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools
EOF

source ~/.bashrc
```

### 5. SDK パッケージのインストール

```bash
echo "y" | ~/android-sdk/cmdline-tools/latest/bin/sdkmanager \
  "platform-tools" \
  "platforms;android-34" \
  "build-tools;34.0.0"
```

**所要時間**: 約3-5分
**ディスク使用量**: 約500MB

### 6. 動作確認

```bash
ls ~/android-sdk/platforms/android-34/android.jar
```

`android.jar` が存在すれば成功です。

## ワイヤレスADBのセットアップ

ワイヤレスADBを使用することで、Termuxから自動的にAPKをインストールできます。

### 🚨 重要な注意事項

**Termux版adbには既知の問題があります:**
- ARM64アーキテクチャでの直接ペアリングは不可能
- 初回のみPC経由でのセットアップが必要
- 一度セットアップすれば、以降は完全自動化可能

詳細: [GitHub Issue #24984](https://github.com/termux/termux-packages/issues/24984)

### セットアップ手順

#### 1. Android側の設定

設定 → 開発者向けオプション → 以下をONにする:
- **USBデバッグ**
- **ワイヤレスデバッグ**

#### 2. PC側の準備

**Mac:**
```bash
brew install android-platform-tools
```

**Windows:**
- [Platform Tools](https://developer.android.com/tools/releases/platform-tools)をダウンロード
- PATHに追加

**Linux:**
```bash
sudo apt install adb
```

#### 3. USB接続してセットアップ

1. デバイスをUSBでPCに接続
2. PCで以下を実行:

```bash
# デバイス認識確認
adb devices

# ワイヤレスモードに切り替え
adb tcpip 5555
```

3. USBケーブルを **抜く**

#### 4. Termuxから接続

デバイスのIPアドレスを確認（設定 → Wi-Fi → 接続中のネットワーク）し、Termuxで実行:

```bash
# 例: IPアドレスが 192.168.1.100 の場合
adb connect 192.168.1.100:5555
```

初回は認証ダイアログが表示されるので「許可」をタップ。

#### 5. 接続確認

```bash
adb devices
```

以下のように表示されればOK:
```
List of devices attached
192.168.1.100:5555    device
```

### 接続の永続化

この設定は以下の条件で保持されます:
- ✅ デバイス再起動後も有効
- ✅ Termux再起動後も有効
- ✅ Wi-Fi接続を維持している限り有効

接続が切れた場合は再度 `adb connect` を実行するだけです。

## 動作確認

### テストプロジェクトのビルド

```bash
cd ~/test-android-app
gradle assembleDebug
```

**期待される結果:**
```
BUILD SUCCESSFUL in 43s
```

### 自動インストール＆起動

```bash
./auto-dev.sh
```

**期待される動作:**
1. APKビルド
2. 自動インストール
3. アプリ自動起動

人間の操作なしで完了すればセットアップ成功です！

## 次のステップ

- [トラブルシューティング](TROUBLESHOOTING.md)を確認
- プロジェクトの`build.gradle.kts`をカスタマイズ
- 開発サイクルを回してみる

## ディスク使用量まとめ

| 項目 | サイズ |
|------|--------|
| 基本ツール | 約1GB |
| Android SDK | 約500MB |
| Gradleキャッシュ | 約200MB |
| **合計** | **約1.7GB** |

非常に軽量で、PCの開発環境（10GB以上）と比べて遥かに省スペースです。
