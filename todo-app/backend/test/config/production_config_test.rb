require "test_helper"
require "open3"

# 本番の設定はテスト環境では読まれないため、本番として起動して確かめる
class ProductionConfigTest < ActiveSupport::TestCase
  test "production requires https and hides error details" do
    script = <<~RUBY
      config = Rails.application.config
      puts [ config.force_ssl, config.assume_ssl, config.consider_all_requests_local ].inspect
    RUBY
    output, status = Open3.capture2e(
      { "RAILS_ENV" => "production", "SECRET_KEY_BASE" => "only-for-this-test" },
      RbConfig.ruby, "bin/rails", "runner", script, chdir: Rails.root.to_s
    )

    assert status.success?, output
    assert_equal "[true, true, false]", output.lines.last.chomp
  end

  test "passwords and emails are kept out of the log" do
    filter = ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters)
    filtered = filter.filter("email" => "owner@example.com", "password" => "owner-password-1", "title" => "ok")

    assert_equal({ "email" => "[FILTERED]", "password" => "[FILTERED]", "title" => "ok" }, filtered)
  end
end
