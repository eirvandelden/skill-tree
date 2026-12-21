require "test_helper"

class FirstRunTest < ActionDispatch::IntegrationTest
  test "first run creates the administrator" do
    User.destroy_all

    post first_run_path, params: { user: { name: "Parent", email: "parent@example.com", password: "password" } }

    assert_redirected_to root_url
    assert_predicate User.find_by!(email: "parent@example.com"), :admin?
    follow_redirect!

    assert_response :success
  end
end
