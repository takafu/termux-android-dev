# トラブルシューティングガイド

Termux Android開発環境でよくある問題と解決策をまとめています。

## 目次

- [ビルドエラー](#ビルドエラー)
- [ADB接続問題](#adb接続問題)
- [インストール問題](#インストール問題)
- [パフォーマンス問題](#パフォーマンス問題)

---

## ビルドエラー

### ❌ `error: protocol fault (couldn't read status message): Success`

**症状:**
- Termux内でadbペアリング時にエラーが発生
- ワイヤレスデバッグに接続できない

**原因:**
Termux版adbのARM64アーキテクチャにおける既知のバグです。

**解決策:**
PC経由で初回セットアップが必要です:

```bash
# PCで実行
adb tcpip 5555

# Termuxから接続
adb connect <デバイスのIP>:5555
```

詳細: [GitHub Issue #24984](https://github.com/termux/termux-packages/issues/24984)

---

### ❌ `AAPT2 aapt2-8.7.3-12006047-linux Daemon: Unexpected error`

**症状:**
- ビルド時に AAPT2 がエラーで停止
- `Syntax error: "(" unexpected`

**原因:**
GradleがダウンロードしたAApt2がx86_64バイナリで、ARM64で動作しない。

**解決策:**
`gradle.properties` に以下を追加:

```properties
android.aapt2FromMavenOverride=/data/data/com.termux/files/usr/bin/aapt2
```

---

### ❌ `No package ID 7f found for ID 0x7f...`

**症状:**
- ビルドログに大量の "No package ID 7f" エラー
- しかしビルド自体は成功する

**原因:**
AAPT2のログ出力であり、実際のエラーではありません。

**対処:**
無視して問題ありません。ビルドが `BUILD SUCCESSFUL` なら正常です。

---

### ❌ `Could not resolve all files for configuration`

**症状:**
- 依存関係の解決に失敗
- `core-for-system-modules.jar` が見つからない

**解決策:**

1. `local.properties` を作成:
```properties
sdk.dir=/data/data/com.termux/files/home/android-sdk
```

2. SDKが正しくインストールされているか確認:
```bash
ls ~/android-sdk/platforms/android-34/android.jar
```

---

## ADB接続問題

### ❌ `failed to authenticate to <IP>:5555`

**症状:**
- adb connect は成功するが認証に失敗

**解決策:**
デバイスに認証ダイアログが表示されているはずです:

1. デバイスの画面を確認
2. 「このコンピュータからのUSBデバッグを常に許可する」をチェック
3. 「許可」をタップ
4. 再度 `adb connect` を実行

---

### ❌ `adb: no devices/emulators found`

**症状:**
- `adb devices` で何も表示されない

**原因と解決策:**

**ケース1: 接続が切れた**
```bash
# Wi-Fiが同じネットワークか確認
# デバイスのIPアドレスを確認して再接続
adb connect 192.168.x.x:5555
```

**ケース2: デバイスが再起動した**
```bash
# PC経由で再度セットアップ（USB接続）
adb tcpip 5555
```

**ケース3: adbデーモンの問題**
```bash
# adbサーバーを再起動
adb kill-server
adb start-server
adb connect 192.168.x.x:5555
```

---

### ❌ `error: closed`

**症状:**
- adb install 実行時に `error: closed` が表示される

**解決策:**
```bash
# 接続を確認
adb devices

# 接続が切れていたら再接続
adb connect 192.168.x.x:5555

# 再度インストール
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

---

## インストール問題

### ❌ `There was a problem parsing the package`

**症状:**
- Termuxからのインストールでパースエラー
- しかしファイルマネージャーからは正常にインストール可能

**原因:**
Termux経由でのインストーラー起動に制限があります。

**解決策:**

**オプション1: ADB経由（推奨）**
```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

**オプション2: 手動インストール**
```bash
# Downloadsフォルダにコピー
cp app/build/outputs/apk/debug/app-debug.apk ~/storage/downloads/

# ファイルマネージャーで開く
am start -a android.intent.action.VIEW \
  -d "file:///storage/emulated/0/Download" \
  -t "resource/folder"
```

---

### ❌ `INSTALL_FAILED_UPDATE_INCOMPATIBLE`

**症状:**
- 既存アプリの更新インストールに失敗

**原因:**
署名が異なるAPKをインストールしようとしています。

**解決策:**
```bash
# 既存アプリをアンインストール
adb uninstall com.example.test

# 再インストール
adb install app/build/outputs/apk/debug/app-debug.apk
```

または `-r` オプションで強制再インストール:
```bash
adb install -r app/build/outputs/apk/debug/app-debug.apk
```

---

## パフォーマンス問題

### 🐌 ビルドが遅い

**症状:**
- 初回ビルドに5分以上かかる
- 2回目以降も1分以上かかる

**解決策:**

1. **Gradleキャッシュを有効化** (`gradle.properties`):
```properties
org.gradle.caching=true
org.gradle.parallel=true
org.gradle.configureondemand=true
```

2. **メモリ設定を調整**:
```properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
```

3. **不要な依存関係を削除**:
```kotlin
dependencies {
    // 本当に必要なものだけ残す
}
```

---

### 💾 ストレージ不足

**症状:**
- ビルド中にストレージエラー
- Gradleキャッシュが肥大化

**解決策:**

```bash
# Gradleキャッシュをクリア
rm -rf ~/.gradle/caches/

# ビルド生成物をクリア
cd ~/test-android-app
gradle clean

# 不要なAPKを削除
rm ~/storage/downloads/app-debug*.apk
```

---

### 🔋 バッテリー消費が激しい

**症状:**
- ビルド中のバッテリー消費が大きい

**対策:**

1. **充電しながら作業**
2. **省電力モードを一時的にオフ**
3. **バックグラウンドアプリを制限**

---

## デバッグのヒント

### ログの確認

```bash
# アプリのログを監視
adb logcat | grep -i "com.example.test"

# ビルドログの詳細表示
gradle assembleDebug --stacktrace --info
```

### 環境確認

```bash
# Java バージョン確認
java -version

# Kotlin バージョン確認
kotlinc -version

# Gradle バージョン確認
gradle --version

# ADB 接続確認
adb devices
```

---

## それでも解決しない場合

1. **Termuxを再起動**
```bash
exit
# Termuxアプリを完全終了して再起動
```

2. **デバイスを再起動**

3. **クリーンビルド**
```bash
gradle clean
rm -rf .gradle/
gradle assembleDebug
```

4. **GitHubでIssueを作成**
- エラーメッセージ全文
- 実行したコマンド
- 環境情報（Android バージョン、デバイス名）
を含めてください。

---

## 参考リンク

- [Termux Wiki](https://wiki.termux.com/)
- [Android Developers - Build from Command Line](https://developer.android.com/build/building-cmdline)
- [Gradle User Guide](https://docs.gradle.org/current/userguide/userguide.html)
- [ADB Documentation](https://developer.android.com/tools/adb)
