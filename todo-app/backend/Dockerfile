FROM ruby:3.4.13

WORKDIR /app

RUN useradd --uid 1000 --create-home rails

# 本番用のイメージでは development:test を渡し、開発用の gem を入れない
ARG BUNDLE_WITHOUT=""
ENV BUNDLE_WITHOUT=$BUNDLE_WITHOUT

# gem のビルドに必要な gcc と MySQL のライブラリは ruby イメージに含まれるため、apt-get は使わない
COPY Gemfile Gemfile.lock ./
RUN BUNDLE_FROZEN=true bundle install

COPY . .

# アプリが書き込む場所だけ、実行ユーザーのものにする
RUN mkdir -p log tmp storage && chown -R rails:rails log tmp storage

USER rails

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]
