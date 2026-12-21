require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  test "welcome" do
    user = users(:user)
    mail = UserMailer.welcome(user)

    assert_equal "Welcome to #{Rails.application.class.module_parent_name}!", mail.subject
    assert_equal [ user.email ], mail.to
    assert_match user.email, mail.body.encoded
  end
end
