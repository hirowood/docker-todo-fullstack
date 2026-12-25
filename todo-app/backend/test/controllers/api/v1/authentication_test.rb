require "test_helper"

class Api::V1::AuthenticationTest < ActionDispatch::IntegrationTest
  test "every todo operation needs a login" do
    path = "/api/v1/todos/#{todos(:one).id}"
    body = { todo: { title: "forged" } }

    assert_no_difference("Todo.count") do
      get "/api/v1/todos"
      assert_response :unauthorized
      get path
      assert_response :unauthorized
      post "/api/v1/todos", params: body, as: :json
      assert_response :unauthorized
      patch path, params: body, as: :json
      assert_response :unauthorized
      put path, params: body, as: :json
      assert_response :unauthorized
      delete path
      assert_response :unauthorized
    end
    assert_equal "MyString", todos(:one).reload.title
  end

  # API を増やしたときに、ログインの確認を付け忘れたら失敗させる
  test "every api route except login needs a login" do
    routes = Rails.application.routes.routes.filter_map do |route|
      path = route.path.spec.to_s.delete_suffix("(.:format)").gsub(/:\w+/, "1")
      [ route.verb, path ] if path.start_with?("/api/")
    end
    assert_includes routes, [ "POST", "/api/v1/session" ]
    assert_operator routes.size, :>=, 9

    (routes - [ [ "POST", "/api/v1/session" ] ]).each do |verb, path|
      process verb.downcase.to_sym, path, as: :json
      assert_equal 401, response.status, "#{verb} #{path}"
    end
  end

  test "a made-up cookie is rejected" do
    session = users(:owner).sessions.create!

    [ session.id.to_s, "x", "#{session.id}--#{'0' * 40}" ].each do |value|
      cookies[:session_id] = value
      get "/api/v1/todos"
      assert_response :unauthorized
    end
  end
end
