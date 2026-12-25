-- 開発用の DB を初めて作るときだけ実行される。
-- todo_development と todo_user は、compose の MYSQL_DATABASE と MYSQL_USER から作られる。

-- テスト用の DB
CREATE DATABASE IF NOT EXISTS todo_test;
GRANT ALL PRIVILEGES ON todo_test.* TO 'todo_user'@'%';
