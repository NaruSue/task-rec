# MVPの実装状況

## 実装済み

- メールアドレス登録と30分有効の確認リンク送信
- メールリンクを利用者が開いて確認操作した後のパスワード設定
- メールアドレス・パスワードでのログインとログアウト
- ログイン利用者によるJPEG / PNG / WebP画像のアップロード（15MBまで）
- 写真をアップロード日時順に一覧表示
- JPEG EXIFの撮影日時・GPS読込
- EXIF GPSがない写真へのブラウザー位置情報の任意追加
- アップロード日時の保存
- 画像ファイルは公開領域外に保存し、本人の認証時だけ返却

## 未実装

- コメント、個別写真の編集・削除
- 地図表示、サムネイル生成
- パスワード再設定、メールアドレス変更、アカウント削除
- 登録・ログインの高度なレート制限と管理機能

## 配置先

- URL: https://loose.bz/task-rec/
- アプリ: /home/codex/task-rec/
- 秘密設定: /home/codex/task-rec/.env（Git対象外）
- 写真: /home/codex/task-rec/storage/photos/（公開領域外）
- PostgreSQL: task_rec DB、task_rec_appロール
- Nginx: /etc/nginx/snippets/task-rec.conf。設定原本は D:\github\vps-management\doc\task-rec-nginx.conf

## 確認状況

2026-12-10にPHP構文、Nginx設定、公開ページを確認。使い捨てアカウントによるログイン、画像アップロード、一覧表示、ログイン必須の画像取得を確認し、テストデータは削除した。実際の受信メールアドレスを使った認証リンク到達は未確認。
