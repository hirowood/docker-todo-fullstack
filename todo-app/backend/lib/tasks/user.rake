require "io/console"

namespace :user do
  desc "アカウントを作る。同じメールアドレスがあれば、パスワードを変えて全端末をログアウトさせる"
  task set: :environment do
    # パスワードを引数で受け取ると、コマンドの履歴に残る。必ず入力してもらい、画面にも出さない
    ask = lambda do |label, hidden: false|
      print label
      line = hidden && $stdin.tty? ? $stdin.noecho(&:gets).tap { puts } : $stdin.gets
      line.to_s.chomp
    end

    email = ask.call("メールアドレス: ")
    password = ask.call("パスワード (#{User::PASSWORD_MIN_LENGTH}文字以上。入力しても表示されません): ", hidden: true)
    abort "\nパスワードは#{User::PASSWORD_MIN_LENGTH}文字以上にしてください。変更していません。" if password.length < User::PASSWORD_MIN_LENGTH
    abort "\n2回の入力が一致しません。変更していません。" if password != ask.call("もう一度: ", hidden: true)

    user = User.find_or_initialize_by(email: email)
    created = user.new_record?
    user.password = password
    abort "\n変更していません: #{user.errors.full_messages.join(', ')}" unless user.valid?

    User.transaction do
      user.save!
      user.sessions.destroy_all
    end
    puts created ? "\nアカウントを作りました。" : "\nパスワードを変え、ログイン中の端末をすべてログアウトさせました。"
  end
end
