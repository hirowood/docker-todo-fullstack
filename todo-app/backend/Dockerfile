FROM ruby:3.2.0

# 作業ディレクトリを設定
WORKDIR /app

# gem のビルドに必要な gcc と MySQL のライブラリは ruby イメージに含まれる。
# Debian 11 のパッケージは取得できなくなっているため、apt-get は使わない

# GemfileとGemfile.lockをコピー
COPY Gemfile Gemfile.lock ./

# Bundlerをインストールしてgemをインストール
RUN bundle install

# アプリケーションコードをコピー
COPY . .

# ポートを公開
EXPOSE 3000

# Railsサーバーを起動
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
