# todo-app のルール

## インターネットに公開する前の必須条件

次の4つをすべて満たすまで、このアプリをインターネットに公開しない。

| 条件 | 満たしたと言える状態 |
|---|---|
| API に認証がある | ログインなしの要求が、一覧・詳細・作成・更新・削除のすべてで 401 になる |
| `backend` が root 以外で動く | 確認コマンド 2 の結果が `0` 以外になる |
| DB のパスワードを変えてある | 確認コマンド 3 が両方 `0`、4 が `1`、5 が `4` になる |
| `SECRET_KEY_BASE` を変えてある | 確認コマンド 3 が両方 `0`、5 が `4` になる |

「公開」には、サーバーやクラウドへのデプロイ、ngrok などのトンネル、ルーターのポート開放、
`docker-compose.yml` のポートを `127.0.0.1` 以外に開くことを含む。

### 守り方

- 公開につながる作業を頼まれたら、先に4つの条件を確認する。
- 満たしていない条件があれば公開の作業に進まず、どれが足りないかを利用者に伝える。
- 条件を満たしたかどうかは、過去の記録ではなく、その時点の確認結果で判断する。
- 新しいパスワードや鍵の値を、コミット・ログ・会話に出さない。

### 確認コマンド

公開するのは `docker-compose.prod.yml` なので、これを起動した状態で確認する。

```bash
# 1. ログインなしの一覧取得 (401 なら合格。ほかの操作はテストで確認する)
curl -s -o /dev/null -w '%{http_code}\n' "http://$(docker compose -f docker-compose.prod.yml port frontend 3000)/api/v1/todos"

# 2. backend を動かしているユーザー (0 は root なので不合格)
docker compose -f docker-compose.prod.yml exec -T backend id -u

# 3. パスワード類のうち ${名前:?} の形になっていない行の数 (両方 0 なら合格)
for f in docker-compose.yml docker-compose.prod.yml; do
  grep -vE '^ *#' "$f" | grep -iE 'PASSWORD|SECRET' | grep -cvE '\$\{[A-Z_]+:\?'
done

# 4. 今のパスワードで DB に接続できるか (1 なら合格)
docker compose -f docker-compose.prod.yml exec -T backend bundle exec rails runner 'puts ActiveRecord::Base.connection.select_value("SELECT 1")'

# 5. 実際に使われている4つの値のうち、init_env.rb が作る長いランダムな形の数 (4 なら合格。値は表示しない)
{ docker compose -f docker-compose.prod.yml exec -T db printenv MYSQL_ROOT_PASSWORD MYSQL_PASSWORD
  docker compose -f docker-compose.prod.yml exec -T backend printenv DATABASE_PASSWORD SECRET_KEY_BASE
} | grep -cE '^([0-9a-f]{48}|[0-9a-f]{128})$'
```

### 変更するときの注意

- 以前の値は公開リポジトリの履歴に残っているため、使い回さない。値は `scripts/init_env.rb` で作る。
- compose のパスワード類は `${名前:?}` の形を保ち、既定値を付けない。値がなければ起動しないようにするため。
- 作成済みの DB のパスワードは、環境変数を変えても変わらない。MySQL の中でも変更する。
- ログインの確認は `ApplicationController` がすべての API に適用している。除外するのはログインの操作だけにする。
