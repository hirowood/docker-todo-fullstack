require "test_helper"

class LoginAttemptStoreTest < ActiveSupport::TestCase
  # 数え漏れると、同時に試すことで上限より多くログインを試せてしまう
  test "counts every attempt made at the same time" do
    store = Api::V1::SessionsController::LOGIN_ATTEMPTS
    store.clear

    20.times.map { Thread.new { 5.times { store.increment("visitor", 1, expires_in: 15.minutes) } } }.each(&:join)

    assert_equal 101, store.increment("visitor", 1, expires_in: 15.minutes)
  end
end
