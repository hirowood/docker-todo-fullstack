require "test_helper"

class Api::V1::TodosControllerTest < ActionDispatch::IntegrationTest
  # ブラウザーが事前確認 (プリフライト) なしで別サイトから送れる形式。
  # これらを受け付けると、外部サイトから Todo を作られる (CSRF)。
  CROSS_SITE_CONTENT_TYPES = %w[
    application/x-www-form-urlencoded
    multipart/form-data
    text/plain
  ].freeze

  CROSS_SITE_CONTENT_TYPES.each do |content_type|
    test "create rejects #{content_type}" do
      assert_no_difference("Todo.count") do
        post "/api/v1/todos?todo[title]=forged", headers: { "CONTENT_TYPE" => content_type }
      end
      assert_response :unsupported_media_type
    end
  end

  test "create rejects a form body" do
    assert_no_difference("Todo.count") do
      post "/api/v1/todos", params: { todo: { title: "forged" } }
    end
    assert_response :unsupported_media_type
  end

  test "create rejects a request without content type" do
    assert_no_difference("Todo.count") do
      post "/api/v1/todos?todo[title]=forged"
    end
    assert_response :unsupported_media_type
  end

  test "update rejects a form body" do
    todo = todos(:one)
    patch "/api/v1/todos/#{todo.id}", params: { todo: { title: "forged" } }
    assert_response :unsupported_media_type
    assert_equal "MyString", todo.reload.title
  end

  test "create accepts json" do
    assert_difference("Todo.count", 1) do
      post "/api/v1/todos", params: { todo: { title: "ok" } }, as: :json
    end
    assert_response :created
  end

  test "create accepts json with charset" do
    assert_difference("Todo.count", 1) do
      post "/api/v1/todos", params: { todo: { title: "ok" } }.to_json,
                            headers: { "CONTENT_TYPE" => "application/json; charset=utf-8" }
    end
    assert_response :created
  end

  test "update accepts json" do
    todo = todos(:one)
    put "/api/v1/todos/#{todo.id}", params: { todo: { completed: true } }, as: :json
    assert_response :success
    assert todo.reload.completed
  end

  test "index, show and destroy work without a body" do
    todo = todos(:one)
    get "/api/v1/todos"
    assert_response :success
    get "/api/v1/todos/#{todo.id}"
    assert_response :success
    assert_difference("Todo.count", -1) { delete "/api/v1/todos/#{todo.id}" }
    assert_response :no_content
  end
end
