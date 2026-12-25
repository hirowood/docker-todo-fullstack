class Api::V1::SessionsController < ApplicationController
  # 回数はファイルに記録し、Rails のプロセスが複数でも合算されるようにする
  LOGIN_ATTEMPTS = LoginAttemptStore.new(Rails.root.join("tmp/cache/login_attempts", Rails.env))

  skip_before_action :require_login, only: :create

  rate_limit to: 10, within: 15.minutes, only: :create, store: LOGIN_ATTEMPTS, by: -> { visitor_line }, with: -> {
    render json: { error: "試した回数が多すぎます。15分ほど待ってからやり直してください" }, status: :too_many_requests
  }

  # POST /api/v1/session
  def create
    password = params[:password].to_s
    # bcrypt はヌル文字を含む値を受け取るとエラーになるため、照合せずに断る
    user = User.authenticate_by(email: params[:email].to_s, password: password) unless password.include?("\0")

    if user
      cookies.signed[:session_id] = {
        value: user.sessions.create!.id,
        expires: Session::LIFETIME,
        httponly: true,
        same_site: :lax,
        secure: Rails.application.config.force_ssl
      }
      render json: { email: user.email }, status: :created
    else
      # どちらが違うかを伝えると、登録済みのメールアドレスを調べられてしまう
      render json: { error: "メールアドレスまたはパスワードが違います" }, status: :unauthorized
    end
  end

  # GET /api/v1/session
  def show
    render json: { email: current_user.email }
  end

  # DELETE /api/v1/session
  def destroy
    current_session.destroy!
    cookies.delete(:session_id)
    head :no_content
  end

  private

  # IPv6 は1つの回線の中でアドレスをいくらでも変えられるため、回線を表す先頭の /64 で数える。
  # native は、IPv6 の形で書かれた IPv4 (::ffff:203.0.113.1) を元の IPv4 に戻す
  def visitor_line
    ip = IPAddr.new(request.remote_ip).native
    ip.ipv6? ? ip.mask(64).to_s : ip.to_s
  end
end
