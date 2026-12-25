require "test_helper"

class Api::V1::SessionsControllerTest < ActionDispatch::IntegrationTest
  test "login sets a cookie that scripts cannot read" do
    log_in
    assert_response :created
    assert_equal({ "email" => "owner@example.com" }, response.parsed_body)

    cookie = response.headers["Set-Cookie"].to_s.downcase
    assert_includes cookie, "session_id="
    assert_includes cookie, "httponly"
    assert_includes cookie, "samesite=lax"

    get "/api/v1/session"
    assert_response :success
    assert_equal({ "email" => "owner@example.com" }, response.parsed_body)
  end

  test "the cookie expires after 14 days" do
    log_in
    expires = Time.zone.parse(response.headers["Set-Cookie"].to_s[/expires=([^;]+)/i, 1])
    assert_in_delta 14.days.from_now, expires, 1.minute
  end

  test "the cookie is sent only over https when https is required" do
    log_in
    assert_no_match(/;\s*secure/i, response.headers["Set-Cookie"].to_s)

    https!
    with_force_ssl { log_in }
    assert_match(/;\s*secure/i, response.headers["Set-Cookie"].to_s)
  end

  test "login ignores case and spaces around the email" do
    log_in(email: " Owner@Example.COM ")
    assert_response :created
  end

  test "a wrong password and an unknown email get the same answer" do
    log_in(password: "wrong-password-1")
    assert_response :unauthorized
    assert_nil response.headers["Set-Cookie"]
    wrong_password = response.body

    log_in(email: "nobody@example.com")
    assert_response :unauthorized
    assert_equal wrong_password, response.body
  end

  test "broken login requests are refused without an error" do
    [
      {},
      { email: "owner@example.com" },
      { password: "owner-password-1" },
      { email: "owner@example.com", password: "" },
      { email: [ "owner@example.com" ], password: "owner-password-1" },
      { email: { "$ne" => "" }, password: { "$ne" => "" } },
      { email: "owner@example.com", password: "owner\u0000password" },
      { email: "owner@example.com", password: "a" * 10_000 }
    ].each do |params|
      Api::V1::SessionsController::LOGIN_ATTEMPTS.clear
      post "/api/v1/session", params: params, as: :json
      assert_equal 401, response.status, params.inspect.truncate(80)
    end
  end

  test "login does not accept a form" do
    post "/api/v1/session", params: { email: "owner@example.com", password: "owner-password-1" }
    assert_response :unsupported_media_type
  end

  test "the old cookie stops working after logout" do
    log_in
    old_cookie = cookies[:session_id]

    delete "/api/v1/session"
    assert_response :no_content

    cookies[:session_id] = old_cookie
    get "/api/v1/todos"
    assert_response :unauthorized
  end

  test "logging out here keeps other devices logged in" do
    phone = open_session
    phone.extend(LoginHelper).log_in
    log_in
    delete "/api/v1/session"

    phone.get "/api/v1/todos"
    assert_equal 200, phone.response.status
  end

  # Cookie の期限とは別に、DB の行だけでも期限切れになることを確かめる
  test "the login expires after 14 days on the server" do
    log_in
    session = users(:owner).sessions.sole

    session.update!(created_at: 14.days.ago + 1.minute)
    get "/api/v1/todos"
    assert_response :success

    session.update!(created_at: 14.days.ago - 1.minute)
    get "/api/v1/todos"
    assert_response :unauthorized
  end

  test "too many attempts are stopped for 15 minutes" do
    10.times do
      log_in(password: "wrong-password-1")
      assert_response :unauthorized
    end

    log_in
    assert_response :too_many_requests

    travel 15.minutes + 1.second do
      log_in
      assert_response :created
    end
  end

  test "attempts are counted per visitor" do
    10.times { log_in(password: "wrong-password-1", headers: { "X-Forwarded-For" => "203.0.113.1" }) }

    log_in(headers: { "X-Forwarded-For" => "203.0.113.1" })
    assert_response :too_many_requests
    log_in(headers: { "X-Forwarded-For" => "203.0.113.2" })
    assert_response :created
  end

  # IPv6 では、1つの回線 (/64) の中でアドレスをいくらでも変えられる
  test "changing the IPv6 address within one line does not reset the count" do
    10.times do |i|
      log_in(password: "wrong-password-1", headers: { "X-Forwarded-For" => "2001:db8:1:2::#{i + 1}" })
      assert_response :unauthorized
    end

    log_in(headers: { "X-Forwarded-For" => "2001:db8:1:2:ffff:ffff:ffff:ffff" })
    assert_response :too_many_requests
    log_in(headers: { "X-Forwarded-For" => "2001:db8:1:3::1" })
    assert_response :created
  end

  # ::ffff:203.0.113.1 は IPv4 の別の書き方。先頭の /64 で数えると、すべての IPv4 が1つにまとまってしまう
  test "an IPv4 address written as IPv6 is counted as that IPv4 address" do
    10.times { log_in(password: "wrong-password-1", headers: { "X-Forwarded-For" => "::ffff:203.0.113.1" }) }

    log_in(headers: { "X-Forwarded-For" => "203.0.113.1" })
    assert_response :too_many_requests
    log_in(headers: { "X-Forwarded-For" => "::ffff:203.0.113.2" })
    assert_response :created
  end

  # Rack は Forwarded を X-Forwarded-For より優先する。入口が書き足すのは後者なので、前者は使わない
  test "the Forwarded header is ignored" do
    10.times do |i|
      log_in(password: "wrong-password-1", headers: { "X-Forwarded-For" => "203.0.113.1", "Forwarded" => "for=198.51.100.#{i}" })
      assert_response :unauthorized
    end

    log_in(headers: { "X-Forwarded-For" => "203.0.113.1", "Forwarded" => "for=198.51.100.99" })
    assert_response :too_many_requests
  end

  private

  def with_force_ssl
    config = Rails.application.config
    original, config.force_ssl = config.force_ssl, true
    yield
  ensure
    config.force_ssl = original
  end
end
