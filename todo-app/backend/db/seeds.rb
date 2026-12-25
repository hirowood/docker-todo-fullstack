# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create sample todos if none exist
if Todo.count == 0
  Todo.create!([
    {
      title: "Docker環境の構築",
      description: "Rails + Next.js + MySQL の開発環境をDockerで構築する",
      completed: true
    },
    {
      title: "APIエンドポイントの実装",
      description: "Todo CRUD操作のためのRails APIを作成する",
      completed: true
    },
    {
      title: "フロントエンドの開発",
      description: "Next.js + TypeScript でTodo管理画面を作成する",
      completed: false
    },
    {
      title: "認証機能の追加",
      description: "ユーザー登録・ログイン機能を実装する（将来予定）",
      completed: false
    },
    {
      title: "デプロイ準備",
      description: "本番環境への自動デプロイパイプラインを構築する",
      completed: false
    }
  ])
  
  puts "#{Todo.count} todos created!"
else
  puts "#{Todo.count} todos already exist."
end
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
