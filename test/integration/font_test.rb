require "test_helper"

class FontTest < ActionDispatch::IntegrationTest
  test "new kid account has the font on" do
    sign_in_as(users(:admin))
    post admin_users_path, params: { user: { name: "K", email: "k@example.com", password: "password",
                                              password_confirmation: "password", role: "user" } }

    assert_predicate User.find_by!(email: "k@example.com"), :dyslexia_font?
  end

  test "user with the setting on gets the OpenDyslexic font" do
    sign_in_as(users(:kid))
    get root_path

    assert_select "body.dyslexic"
    assert_select "link[href*='dyslexic']"
  end

  test "user with the setting off gets the default font" do
    sign_in_as(users(:other_kid))
    get root_path

    assert_select "body.dyslexic", count: 0
    assert_select "link[href*='dyslexic']", count: 0
  end
end
