# 📝 Full-Stack Todo Application

Docker + Rails + Next.js + MySQL で構築されたモダンなTodoアプリケーション

## 🚀 特徴

- **バックエンド**: Ruby on Rails (API mode)
- **フロントエンド**: Next.js 14 + TypeScript
- **データベース**: MySQL 8.0
- **インフラ**: Docker & Docker Compose
- **スタイリング**: TailwindCSS
- **API**: RESTful API設計

## 📋 機能

- ✅ Todo の作成、編集、削除
- ✅ 完了/未完了の切り替え
- ✅ リアルタイムな進捗表示
- ✅ レスポンシブデザイン
- ✅ TypeScript による型安全性

## 🛠️ 技術スタック

### バックエンド
- Ruby on Rails 7.x (API mode)
- MySQL 8.0
- rack-cors (CORS対応)

### フロントエンド
- Next.js 14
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

2. 環境変数の設定（オプション）
```bash
cp .env.example .env
# 必要に応じて .env ファイルを編集
```

3. Docker コンテナの起動
```bash
# 全サービスを起動
docker-compose up -d

# または、ビルドから実行
docker-compose up --build
```

4. データベースのセットアップ
```bash
# マイグレーション実行
docker-compose exec backend rails db:create
docker-compose exec backend rails db:migrate

# 初期データの投入
docker-compose exec backend rails db:seed
```

5. アプリケーションにアクセス
- **フロントエンド**: http://localhost:3000
- **バックエンドAPI**: http://localhost:3001
- **API Health Check**: http://localhost:3001/up

## 📱 使用方法

1. ブラウザで `http://localhost:3000` にアクセス
2. 「新しいTodoを追加」フォームでタスクを作成
3. チェックボックスで完了/未完了を切り替え
4. 「編集」ボタンでタスクの内容を変更
5. 「削除」ボタンでタスクを削除
6. 上部の統計情報で進捗を確認

## 🔧 開発

### ローカル開発
```bash
# ログの確認
docker-compose logs -f

# バックエンドのコンソール
docker-compose exec backend rails console

# フロントエンドのシェル
docker-compose exec frontend sh
```

### API エンドポイント

#### Todo API
```
GET    /api/v1/todos       # Todo一覧取得
POST   /api/v1/todos       # Todo作成
GET    /api/v1/todos/:id   # Todo詳細取得
PUT    /api/v1/todos/:id   # Todo更新
DELETE /api/v1/todos/:id   # Todo削除
```

#### リクエスト例
```bash
# Todo作成
curl -X POST http://localhost:3001/api/v1/todos \
  -H "Content-Type: application/json" \
  -d '{"todo": {"title": "新しいタスク", "description": "説明", "completed": false}}'

# Todo一覧取得
curl http://localhost:3001/api/v1/todos
```

### データベース操作
```bash
# マイグレーション作成
docker-compose exec backend rails generate migration CreateSomething

# マイグレーション実行
docker-compose exec backend rails db:migrate

# データベースリセット
docker-compose exec backend rails db:reset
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
├── docker-compose.yml      # Docker Compose設定
└── .env                    # 環境変数
```

## 🐛 トラブルシューティング

### よくある問題

#### ポートが使用中の場合
```bash
# 使用中のポートを確認
docker-compose ps
netstat -tulpn | grep :3000

# コンテナを停止
docker-compose down
```

#### データベース接続エラー
```bash
# MySQLコンテナの状態確認
docker-compose logs db

# データベースの再作成
docker-compose exec backend rails db:drop db:create db:migrate db:seed
```

#### npm install エラー
```bash
# node_modulesを削除してクリーンインストール
docker-compose exec frontend rm -rf node_modules
docker-compose exec frontend npm install
```

### ログの確認
```bash
# 全サービスのログ
docker-compose logs -f

# 特定のサービスのログ
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f db
```

## 🚀 本番デプロイ

### 環境変数の設定
```bash
# 本番用環境変数
RAILS_ENV=production
NODE_ENV=production
DATABASE_URL=postgresql://user:password@host:port/database
SECRET_KEY_BASE=your_secret_key_base
```

### Docker本番ビルド
```bash
# 本番用Dockerfile作成
# docker-compose.prod.yml 作成
docker-compose -f docker-compose.prod.yml up -d
```

## 📈 今後の拡張予定

- [ ] ユーザー認証機能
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
