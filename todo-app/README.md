# 📝 Full-Stack Todo Application

Docker + Rails + Next.js + MySQL で構築されたモダンなTodoアプリケーション

## 🚀 特徴

- **バックエンド**: Ruby on Rails (API mode)
- **フロントエンド**: Next.js 16 + TypeScript
- **データベース**: MySQL 8.4
- **インフラ**: Docker & Docker Compose
- **スタイリング**: TailwindCSS
- **API**: RESTful API設計

## 📋 機能

- ✅ ログイン (アカウントはコマンドで作る。登録画面はない)
- ✅ Todo の作成、編集、削除
- ✅ 完了/未完了の切り替え
- ✅ リアルタイムな進捗表示
- ✅ レスポンシブデザイン
- ✅ TypeScript による型安全性

## 🛠️ 技術スタック

### バックエンド
- Ruby 3.4 / Ruby on Rails 8.1 (API mode)
- MySQL 8.4

### フロントエンド
- Next.js 16 / React 19
- TypeScript
- TailwindCSS
- React Hooks

### 開発環境
- Docker & Docker Compose
- Hot Reload対応

## 🏁 クイックスタート

### 前提条件
- Docker Desktop がインストールされていること
- Docker Compose が利用可能であること

### セットアップ

1. リポジトリのクローン
```bash
git clone <your-repository>
cd todo-app
```

2. パスワードと鍵を作る

ランダムな値を入れた `.env` ができます。すでにあるときは何も変えません。
```bash
docker run --rm -v "${PWD}:/work" -w /work ruby:3.4.13 ruby scripts/init_env.rb
```

起動時に「.env に値がありません」と出るときは、必要な値が入っていない古い `.env` が残っています。
`.env.old` などへ名前を変えてから、もう一度上のコマンドを実行してください。

3. 起動する
```bash
docker compose up -d --build
docker compose exec backend bundle exec rails db:migrate
```

4. アカウントを作る

メールアドレスとパスワード (12文字以上) を聞かれるので、入力します。
同じメールアドレスでもう一度実行すると、パスワードを変更し、ログイン中の端末をすべてログアウトさせます。
```bash
docker compose exec backend bundle exec rails user:set
```

サンプルの Todo を入れるとき (任意):
```bash
docker compose exec backend bundle exec rails db:seed
```

5. http://localhost:3000 を開いてログインする

### 環境変数

`.env` に書きます。上の3つは必須で、なければ起動しません。値を Git に入れないでください。

| 名前 | 内容 |
|---|---|
| `DB_ROOT_PASSWORD` | MySQL の管理者のパスワード |
| `DB_PASSWORD` | アプリが使う MySQL のパスワード |
| `SECRET_KEY_BASE` | ログインの Cookie に署名する鍵 |
| `FRONTEND_PORT` | 画面のポート (省略時 3000)。ほかのアプリと重なるときに変える |
| `BACKEND_PORT` / `MYSQL_HOST_PORT` | 開発用の API と DB のポート (省略時 3001 / 3308) |

DB のパスワードは、DB を初めて作るときに決まります。あとから `.env` だけを変えても変わらず、接続できなくなります。

## 📱 使用方法

1. ブラウザで `http://localhost:3000` にアクセスし、ログイン
2. 「新しいTodoを追加」フォームでタスクを作成
3. チェックボックスで完了/未完了を切り替え
4. 「編集」ボタンでタスクの内容を変更
5. 「削除」ボタンでタスクを削除
6. 上部の統計情報で進捗を確認

## 🔧 開発

### ローカル開発
```bash
# ログの確認
docker compose logs -f

# バックエンドのコンソール
docker compose exec backend bundle exec rails console

# フロントエンドのシェル
docker compose exec frontend sh
```

### API エンドポイント

画面と同じ住所の `/api/v1` に送ると、`frontend` が `backend` へ中継します。
ログイン以外は、ログインしていなければすべて 401 を返します。

#### ログイン
```
POST   /api/v1/session     # ログイン (15分に10回まで)
GET    /api/v1/session     # ログイン中のメールアドレス
DELETE /api/v1/session     # ログアウト
```

#### Todo API
```
GET    /api/v1/todos       # Todo一覧取得
POST   /api/v1/todos       # Todo作成
GET    /api/v1/todos/:id   # Todo詳細取得
PUT    /api/v1/todos/:id   # Todo更新
DELETE /api/v1/todos/:id   # Todo削除
```

### テスト
```bash
docker compose exec -e RAILS_ENV=test backend bundle exec rails db:schema:load
docker compose exec -e RAILS_ENV=test backend bundle exec rails test
```

### 部品を追加・更新したとき

gem と npm の部品はイメージに入っています。`Gemfile.lock` や `package-lock.json` を変えたら、作り直します。
```bash
docker compose up -d --build
```

### データベース操作
```bash
# マイグレーション作成
docker compose exec backend bundle exec rails generate migration CreateSomething

# マイグレーション実行
docker compose exec backend bundle exec rails db:migrate

# データベースの作り直し (Todo もアカウントも消えるため、最後に作り直す)
docker compose exec backend bundle exec rails db:drop db:create db:migrate
docker compose exec backend bundle exec rails user:set
```

## 🏗️ プロジェクト構成

```
todo-app/
├── backend/                # Rails API
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/v1/     # API controllers
│   │   └── models/         # データモデル
│   ├── config/             # Rails設定
│   └── db/                 # マイグレーション・シード
├── frontend/               # Next.js Frontend
│   ├── src/
│   │   ├── app/            # App Router
│   │   ├── components/     # React components
│   │   ├── services/       # API service layer
│   │   └── types/          # TypeScript types
├── mysql/                  # MySQL初期化スクリプト
├── scripts/                # .env を作るスクリプト
├── docker-compose.yml      # 開発用の構成
├── docker-compose.prod.yml # 本番用の構成
└── .env                    # パスワードと鍵 (Git に入れない)
```

## 🐛 トラブルシューティング

### よくある問題

#### ポートが使用中の場合
```bash
# 使用中のポートを確認
docker compose ps
netstat -tulpn | grep :3000

# コンテナを停止
docker compose down
```

#### データベース接続エラー
```bash
# MySQLコンテナの状態確認
docker compose logs db
```

### ログの確認
```bash
# 全サービスのログ
docker compose logs -f

# 特定のサービスのログ
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f db
```

## 🚀 本番用の構成

公開する前に、[CLAUDE.md](CLAUDE.md) の4条件を確認してください。

```bash
docker compose -f docker-compose.prod.yml up -d --build
docker compose -f docker-compose.prod.yml exec backend bundle exec rails user:set
```

- 外から届くのは `frontend` だけです。`backend` と `db` はポートを開きません。
- DB もアカウントも、開発用とは別です。
- 公開先の機械では `scripts/init_env.rb` で `.env` を新しく作ります。開発用の `.env` を写すと、
  ログインの Cookie に使う鍵まで同じになるためです。
- 開発用と同時に動かすときは、`FRONTEND_PORT` で片方のポートを変えます。

### インターネットに公開するとき

`frontend` は `127.0.0.1` だけに開いています。HTTPS を受け持つ入口 (リバースプロキシー) を
同じ機械に置き、そこから `http://127.0.0.1:3000` へつなぎます。入口には次の2つが必要です。

- **HTTPS にする。** ログインの Cookie は HTTPS でしか送られません (`localhost` を除く)。
- **`X-Forwarded-For` に接続元の IP アドレスを書き足すか、上書きする。**
  ログインの回数制限が接続元を見分けるために使います。Caddy は標準で上書きします。
  nginx は `proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;` を設定します。

この設定が漏れていても画面は普通に動くため、見ただけでは気づけません。入口を置いたら必ず確かめてください。
接続元を偽りながらログインに11回失敗し、`429` と出れば合格です。`401` なら設定が漏れていて、
パスワードを何度でも試せる状態です。(合格すると、試した接続元は15分間ログインできなくなります)

```bash
URL=https://公開する住所
for i in $(seq 11); do
  curl -s -o /dev/null -w '%{http_code}\n' -H "X-Forwarded-For: 198.51.100.$i" \
    -H 'Content-Type: application/json' -d '{"email":"check@example.com","password":"check"}' \
    "$URL/api/v1/session"
done | tail -1
```

バックアップは自動では取りません。公開先が決まったら、別に用意してください。

## 📈 今後の拡張予定

- [ ] チーム機能・共有Todo
- [ ] 期限設定・通知機能
- [ ] タグ・カテゴリ機能
- [ ] データエクスポート機能
- [ ] ダークモード対応
- [ ] PWA対応
- [ ] テスト自動化

## 🤝 貢献

プルリクエストやイシューの報告を歓迎します！

## 📄 ライセンス

このプロジェクトはMITライセンスの下でライセンスされています。

## 👨‍💻 開発者

作成者: Full-Stack Developer
- Docker + Rails + Next.js による フルスタック開発

---

**Happy Coding! 🎉**
