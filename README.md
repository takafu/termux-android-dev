# Android Build in Termux - Test Project

Termux内で完全にAndroidアプリをビルド・インストールできる環境のテストプロジェクトです。

## 概要

このプロジェクトは、以下を実証します：

- ✅ Termux内での完全なAndroidビルド環境構築
- ✅ Kotlin + GradleでのモダンなAndroid開発
- ✅ ワイヤレスADB経由での自動インストール
- ✅ PC不要の開発サイクル（初回セットアップ以外）

## 開発環境

- **デバイス**: Android 15 (Galaxy S24)
- **Termux**: 最新版
- **ビルド時間**: 約4秒（キャッシュ時）/ 約43秒（初回）
- **APKサイズ**: 約830KB（依存関係なし）

## クイックスタート

### 自動ビルド＆インストール

```bash
./auto-dev.sh
```

これだけで：
1. APKビルド
2. 自動インストール
3. アプリ自動起動

全て完全自動で実行されます。

## ドキュメント

詳細なセットアップ手順とトラブルシューティングは以下を参照：

- [Termux環境構築ガイド](docs/TERMUX_SETUP.md) - 開発環境の構築手順
- [トラブルシューティング](docs/TROUBLESHOOTING.md) - よくある問題と解決策

## スクリプト

- `auto-dev.sh` - 完全自動化開発フロー（ビルド→インストール→起動）
- `build-open-folder.sh` - ビルド後にDownloadsフォルダを開く（ADB未使用時）
- `quick-dev.sh` - 半自動化版（通知機能付き）

## 必要な環境

- Android 11以上（ワイヤレスADB用）
- Termux
- 初回のみPCとUSBケーブル（ワイヤレスADBセットアップ用）

## ライセンス

MIT License

## 参考リンク

- [Termux](https://termux.dev/)
- [Android Developers](https://developer.android.com/)
- [Kotlin](https://kotlinlang.org/)
