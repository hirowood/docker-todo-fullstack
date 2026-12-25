require "test_helper"
require "rake"

class UserTaskTest < ActiveSupport::TestCase
  setup do
    Rails.application.load_tasks unless Rake::Task.task_defined?("user:set")
    Rake::Task["user:set"].reenable
  end

  test "creates a user" do
    assert_difference("User.count", 1) { run_task("New@Example.com", "a-new-password", "a-new-password") }
    assert User.authenticate_by(email: "new@example.com", password: "a-new-password")
  end

  test "changes the password and logs out every device" do
    users(:owner).sessions.create!
    assert_no_difference("User.count") { run_task("owner@example.com", "a-new-password", "a-new-password") }

    assert_equal 0, Session.where(user: users(:owner)).count
    assert User.authenticate_by(email: "owner@example.com", password: "a-new-password")
    assert_nil User.authenticate_by(email: "owner@example.com", password: "owner-password-1")
  end

  test "refuses a short or mistyped password and keeps the old one" do
    [ [ "short-pass1", "short-pass1" ], [ "a-new-password", "a-new-passw0rd" ], [ "", "" ] ].each do |first, second|
      assert_raises(SystemExit) { run_task("owner@example.com", first, second) }
      Rake::Task["user:set"].reenable
    end
    assert User.authenticate_by(email: "owner@example.com", password: "owner-password-1")
  end

  test "never prints the password" do
    assert_not_includes run_task("new@example.com", "a-new-password", "a-new-password"), "a-new-password"
  end

  private

  def run_task(*lines)
    original = $stdin
    $stdin = StringIO.new(lines.join("\n") + "\n")
    capture_io { Rake::Task["user:set"].invoke }.join
  ensure
    $stdin = original
  end
end
