# ログインを試した回数の置き場所。
# FileStore だけでは、同時に届いた分を数え漏れることがあるため、1件ずつ順番に数える。
class LoginAttemptStore < ActiveSupport::Cache::FileStore
  def increment(name, amount = 1, **options)
    FileUtils.mkdir_p(cache_path)
    File.open(File.join(cache_path, "lock"), File::RDWR | File::CREAT) do |file|
      file.flock(File::LOCK_EX)
      super(name, amount, **options)
    end
  end
end
