require "test_helper"

class Api::V1::TodosControllerTest < ActionDispatch::IntegrationTest
  # ブラウザーが事前確認 (プリフライト) なしで別サイトから送れる形式。
  # これらを受け付けると、外部サイトから Todo を作られる (CSRF)。
  CROSS_SITE_CONTENT_TYPES = %w[
    application/x-www-form-urlencoded
    multipart/form-data
    text/plain
  ].freeze

  setup do
    log_in
    assert_response :created
  end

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

  test "values that do not fit are refused without an error" do
    todo = todos(:one)

    [ { title: "a" * 256 }, { title: "a", description: "a" * 70_000 } ].each do |values|
      assert_no_difference("Todo.count") { post "/api/v1/todos", params: { todo: values }, as: :json }
      assert_response :unprocessable_entity
      patch "/api/v1/todos/#{todo.id}", params: { todo: values }, as: :json
      assert_response :unprocessable_entity
    end
    assert_equal "MyString", todo.reload.title

    post "/api/v1/todos", params: { todo: { title: "a" * 255 } }, as: :json
    assert_response :created
  end

  test "a todo of the wrong shape is refused without an error" do
    [ { todo: [ "x" ] }, { todo: "x" }, { todo: nil }, {} ].each do |body|
      assert_no_difference("Todo.count") { post "/api/v1/todos", params: body, as: :json }
      assert_equal 400, response.status, body.inspect
    end
  end

  test "index returns only my todos" do
    get "/api/v1/todos"
    assert_equal todos(:one, :two).map(&:id).sort, response.parsed_body.map { |todo| todo["id"] }.sort
  end

  test "another user's todo is not found" do
    path = "/api/v1/todos/#{todos(:others).id}"

    get path
    assert_response :not_found
    patch path, params: { todo: { title: "stolen" } }, as: :json
    assert_response :not_found
    assert_no_difference("Todo.count") { delete path }
    assert_response :not_found
    assert_equal "Others", todos(:others).reload.title
  end

  test "create and update cannot choose the owner" do
    post "/api/v1/todos", params: { todo: { title: "ok", user_id: users(:other).id } }, as: :json
    assert_response :created
    assert_equal users(:owner).id, Todo.find(response.parsed_body["id"]).user_id

    patch "/api/v1/todos/#{todos(:one).id}", params: { todo: { user_id: users(:other).id } }, as: :json
    assert_equal users(:owner).id, todos(:one).reload.user_id
  end
end
