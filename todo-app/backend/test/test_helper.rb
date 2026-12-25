ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all
  end
end

module LoginHelper
  # fixtures のパスワードは「名前-password-1」
  def log_in(email: "owner@example.com", password: "owner-password-1", headers: {})
    post "/api/v1/session", params: { email: email, password: password }, headers: headers, as: :json
  end
end

class ActionDispatch::IntegrationTest
  include LoginHelper

  # 試した回数は DB の外に残るため、テストごとに消す
  setup { Api::V1::SessionsController::LOGIN_ATTEMPTS.clear }
end
