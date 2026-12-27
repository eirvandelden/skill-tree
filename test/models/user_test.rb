require "test_helper"

class UserTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  test "kid? is true for role user" do
    assert_predicate users(:kid), :kid?
  end

  test "admin? is true for role admin" do
    assert_predicate users(:admin), :admin?
    assert_not users(:admin).kid?
  end

  test "level and reading_language are validated" do
    kid = users(:kid)

    kid.level = 9

    assert_not kid.valid?

    kid.level = 3
    kid.reading_language = "fr"

    assert_not kid.valid?
  end

  test "dyslexia_font defaults to off" do
    assert_not User.new.dyslexia_font?
  end

  test "creating a user enqueues no job" do
    assert_no_enqueued_jobs do
      User.create!(email: "new@example.com", password: "password", name: "New")
    end
  end
end
