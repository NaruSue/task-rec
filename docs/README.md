# task-rec

このフォルダーは https://loose.bz/task-rec で公開する写真保管サイトのソースと資料です。初期MVPをVPSへ配置済みです。現在の機能範囲は [MVPの実装状況](mvp-status.md) を参照してください。

## 資料

- [要件](requirements.md)
- [システム設計](system-design.md)
- [公開・運用設計](operations.md)
- [MVPの実装状況](mvp-status.md)

## 前提と未確定事項

- アプリのバックエンドはVPSにインストール済みのPHP、DBは既存PostgreSQLを使う。
- 公開URLは `https://loose.bz/task-rec/`。
- メール送信はVPSのPostfixをPHP mail() 経由で利用する。実メールアドレスへの到達確認は未実施。
- VPS運用情報の原本は `D:\github\vps-management`。本番のNginx、PHP-FPM、PostgreSQLの設定は別途そこを確認してから変更する。
- 写真の最大容量・容量上限・保存期間・バックアップ保持期間・対応形式は実装前に確定する。

## 大まかな処理

```text
スマートフォンのブラウザー
  └─ HTTPS /task-rec/ ─ Nginx ─ PHPアプリ ─ PostgreSQL
                                      ├─ 写真ファイル（公開領域外）
                                      └─ メール送信（既存手段の確認後に決定）
```

写真ファイル本体は公開Webディレクトリの外に置き、閲覧時はログインと所有者確認を行うPHP経由で返します。DBには検索用メタデータとファイル相対キーを保存します。
