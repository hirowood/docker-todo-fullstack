class ApplicationController < ActionController::API
  include ActionController::Cookies

  # すべての API でログインを確認する。不要な操作だけを、各コントローラーで除外する
  before_action :require_login
  before_action :require_json_for_writes

  rescue_from ActiveRecord::ValueTooLong do
    render json: { error: "入力が長すぎます" }, status: :unprocessable_entity
  end

  private

  def require_login
    render json: { error: "ログインしてください" }, status: :unauthorized unless current_user
  end

  def current_user
    current_session&.user
  end

  def current_session
    @current_session ||= Session.active.find_by(id: cookies.signed[:session_id])
  end

  # フォームや text/plain は、外部サイトからでも CORS の確認なしで送れる (CSRF)。
  # JSON だけを受け付けると必ず確認が入り、許可していないサイトからは書き込めない。
  # DELETE は形式によらず確認が入るため、対象にしない。
  def require_json_for_writes
    return unless request.post? || request.put? || request.patch?
    return if request.media_type == "application/json"

    render json: { error: "Content-Type must be application/json" }, status: :unsupported_media_type
  end
end
