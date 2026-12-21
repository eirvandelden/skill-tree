require "test_helper"

class AdminUsersTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    sign_in_as(users(:admin))
  end

  test "administrator creates a kid account" do
    post admin_users_path, params: { user: kid_params }
    kid = User.find_by!(email: "new_kid@example.com")

    assert_equal [ 3, "nl", "user" ], [ kid.level, kid.reading_language, kid.role ]
    assert_predicate kid, :dyslexia_font?
  end

  test "creating a kid enqueues no mail" do
    assert_no_enqueued_jobs { post admin_users_path, params: { user: kid_params } }
    assert_empty ActionMailer::Base.deliveries
  end

  test "new admin account has the font off" do
    post admin_users_path, params: { user: kid_params.merge(email: "adm@example.com", role: "admin") }

    assert_not User.find_by!(email: "adm@example.com").dyslexia_font?
  end

  test "administrator changes the font setting of a kid" do
    patch admin_user_path(users(:kid)), params: { user: { dyslexia_font: "0" } }

    assert_not users(:kid).reload.dyslexia_font?
  end

  test "administrator promotes a kid to administrator" do
    patch admin_user_path(users(:kid)), params: { user: { role: "admin" } }

    assert_predicate users(:kid).reload, :admin?
  end

  test "an unknown role is ignored" do
    patch admin_user_path(users(:kid)), params: { user: { role: "root", name: "Renamed" } }

    assert_equal [ "user", "Renamed" ], users(:kid).reload.values_at(:role, :name)
  end

  test "new kid form starts with the font on" do
    get new_admin_user_path

    assert_select "input[type=checkbox][name='user[dyslexia_font]'][checked]"
  end

  private

  def kid_params
    { name: "New Kid", email: "new_kid@example.com", password: "password", password_confirmation: "password",
      role: "user", level: 3, reading_language: "nl" }
  end
end
