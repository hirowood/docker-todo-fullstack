class ApplicationController < ActionController::API
  before_action :require_json_for_writes

  private

  # フォームや text/plain は、外部サイトからでも CORS の確認なしで送れる (CSRF)。
  # JSON だけを受け付けると必ず確認が入り、許可していないサイトからは書き込めない。
  # DELETE は形式によらず確認が入るため、対象にしない。
  def require_json_for_writes
    return unless request.post? || request.put? || request.patch?
    return if request.media_type == "application/json"

    render json: { error: "Content-Type must be application/json" }, status: :unsupported_media_type
  end
end
