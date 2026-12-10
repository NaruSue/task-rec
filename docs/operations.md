# 公開・運用設計

## 配置案

- 公開URL: `https://loose.bz/task-rec/`
- PHPアプリの公開部分と内部コード・設定を分ける。秘密設定、ログ、一時アップロード、写真原本は公開Webルートに置かない。
- 写真保存領域はアプリ実行ユーザーだけが書き込み可能とし、定期バックアップ対象へ含める。
- `/task-rec` 固有のNginx location/PHP-FPM連携は既存 `loose.bz` 設定を調査してから設計・変更する。現在の設定を推測で編集しない。

## 2026-12-10 初回MVP配置

- URL: https://loose.bz/task-rec/
- アプリ: /home/codex/task-rec/、PHP 8.3-FPMで実行。
- Nginx route: /etc/nginx/snippets/task-rec.conf を既存 /etc/nginx/conf.d/loose.bz.conf からinclude。設定バックアップは /var/backups/task-rec-20261210/loose.bz.conf。
- Nginx設定テスト後にreloadし、設定テストとHTTPアクセスを確認。
- DB: PostgreSQLの専用 task_rec DBと task_rec_appロールを作成。認証情報は .env のみ。
- 写真保存: /home/codex/task-rec/storage/photos/。ドキュメントルート外でwww-dataのみアクセス可能。
- メール: PHP mail() から既存Postfixを利用。Postfixサービスは稼働中。実利用者の受信箱での到達は未確認。
- ロールバックはNginx include/snippetを戻して公開経路を停止する。写真とDBは誤削除防止のため自動削除しない。

## カメラ撮影・写真詳細の追加（2026-12-10）

- カメラをブラウザーで起動して撮影したJPEGのみを受け付ける。画像ライブラリ選択の入力UIは置かない。`getUserMedia` の利用にはHTTPSと利用者のカメラ許可が必要。
- 写真詳細URL `/task-rec/photo/{id}` をPHP-FPMへルーティングする。
- `database/migrations/20261210_camera_capture_metadata.sql` を `task_rec` DBに適用し、ブラウザー撮影時刻、位置取得元、位置精度を追加する。
- 写真のコメント列と、認証済み本人だけが更新できるコメント保存POST `/task-rec/comment` を追加する。
- 現在地取得チェックは初期オン。未許可・取得失敗時は現在地なしで保存する。画像由来のEXIF GPSは別扱い。
- ロールバックはアプリコードとNginxスニペットを前版へ戻す。追加したDB列は削除せず保持する。

## PWAと30日セッション（2026-12-10）

- /task-rec/manifest.webmanifest と /task-rec/sw.js、SVGアイコンを公開するNginx exact locationを設定する。Service Workerのキャッシュ対象はCSS、マニフェスト、アイコンだけ。認証ページ、写真、位置情報、コメントなどの記録内容はキャッシュしない。
- セッションCookieはHttpOnly、Secure、SameSite=Lax、アプリパス限定で、アクセスごとに30日後へ更新する。PHPセッションのGC期間も30日にする。
- 他サイトのPHPセッションGCと干渉しないよう /home/codex/task-rec/sessions/ に分離し、www-dataだけがアクセスできるモード0700で保持する。環境設定のSESSION_PATHで指定する。
- ログアウト時はサーバー側セッションを破棄し、Cookieも失効させる。
- セッション保存先変更に伴い、更新反映直後は既存利用者が一度ログインし直す必要がある。
- Git管理する版番号は public/index.php とService Workerのキャッシュ版を同時更新する。
- v0.3.2では日時を日本時間に変換し曜日付きで表示する。メニューは外側のクリック／タップとEscapeキーで閉じる。
- v0.5.0は `database/migrations/20261210_password_resets.sql` と `database/migrations/20261210_profile_fields.sql` を適用してから公開する。パスワード再設定トークンはDBにハッシュのみ保存し、メールリンクは30分で失効する。
- プロフィール画像は公開領域外の `storage/avatars/` に保存し、`/task-rec/avatar` でログイン中の本人にだけ返す。写真削除は本人の所有条件でDB行を削除してから、公開領域外の原本を削除する。
- 新規POST route（forgot-password、reset-password、profile、delete-photo）とGET route（forgot-password、reset-password、profile、avatar）をVPS NginxのPHP route allowlistへ含める。プロフィール画像は最大5MB、既存POST本文上限16MB内。
- 2026-12-10反映済み。PostgreSQLに2つのマイグレーションを適用し、パスワード再設定テーブル権限を確認。Nginx変更前の退避は `/var/backups/task-rec-20261210/task-rec.conf.pre-v050`。`nginx -t` 成功後reloadし、ログイン・再設定画面HTTP 200、未認証プロフィール・アバターHTTP 303を確認。

## 初期運用前チェック

- PHP実行バージョン、pdo_pgsql、EXIF、画像処理拡張、PHP-FPM poolと実行ユーザーを確認する。初回配置時点でPHP 8.3、pdo_pgsql、exif、fileinfo、mbstringを確認した。
- PostgreSQLのバージョン、接続方式、既存DB構成、バックアップ手順を確認する。初回配置時点でPostgreSQL 16.14を確認した。
- メール送信の利用可能な方式、送信元ドメイン認証、送信制限、受信テストを確認する。
- Nginx、PHPのリクエスト本文サイズと実行時間を、合意した写真上限に合わせる。
- 写真原本とDBを同じ復旧時点へ戻せるバックアップ/リストア手順を整える。
- 登録のレート制限、ストレージ使用量監視、バックアップ容量監視を整える。

## Gitと秘密情報

- アプリのソースとこの設計資料をGit管理する。
- `.env` 実ファイル、パスワード、トークン、秘密鍵、メール資格情報、DBダンプ、アップロード写真はコミット対象外とする。
- `.env.example` 等には値を入れず、必要なキー名と説明だけを記載する。
- VPS全体の設定・運用記録の原本は `D:\github\vps-management` とし、VPS側の変更が発生した時はその資料も同じ作業中に更新する。

## リリース時に別途決める項目

- 写真形式、最大ファイルサイズ、ユーザー/全体の保存容量、保存期間
- 写真削除とアカウント削除の扱い、DBと画像ファイルのバックアップ保持期間
- 確認メールの有効時間、再送待ち時間、登録済みアドレスへの応答方針
- 写真原本のEXIF保持方針、表示用画像の位置情報除去方針
- SMTP/API、送信元アドレス、メール本文・サイト名
- Gitリポジトリの初期化場所とリモート
