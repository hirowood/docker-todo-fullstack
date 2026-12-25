# パスワードと鍵の値をランダムに作り、.env に保存する。
#
#   docker run --rm -v "${PWD}:/work" -w /work ruby:3.4.13 ruby scripts/init_env.rb
#
# - すでに .env があれば、何も変えずに終了する。
# - 作った値は画面に出さない。

require "securerandom"

path = File.expand_path("../.env", __dir__)

# 記号を含まない16進数にする。compose や MySQL での引用符の扱いを考えずに済む
values = {
  "DB_ROOT_PASSWORD" => SecureRandom.hex(24),
  "DB_PASSWORD" => SecureRandom.hex(24),
  "SECRET_KEY_BASE" => SecureRandom.hex(64)
}

begin
  # EXCL: 同じ名前のファイルがあれば失敗させ、上書きを防ぐ
  File.open(path, File::WRONLY | File::CREAT | File::EXCL, 0o600) do |file|
    values.each { |name, value| file.puts("#{name}=#{value}") }
  end
rescue Errno::EEXIST
  warn ".env はすでにあります。変更していません。作り直すときは、先に .env.old などへ名前を変えてください。"
  exit 1
end

# コンテナの中では root で動くため、フォルダーの持ち主に合わせる (Linux 用)
if Process.uid.zero?
  owner = File.stat(File.dirname(path))
  File.chown(owner.uid, owner.gid, path)
end

puts ".env を作りました: #{values.keys.join(', ')} (値は表示しません)"
