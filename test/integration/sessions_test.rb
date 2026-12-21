require "test_helper"

class SessionsTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:user)
  end

  test "user can sign in" do
    sign_in_as(@user)

    assert_response :redirect
    follow_redirect!

    assert_equal root_path, path
  end

  test "login sets a long-lived session cookie" do
    sign_in_as(@user)

    set_cookie = Array(response.headers["Set-Cookie"]).join("\n")
    expires_match = set_cookie.match(/expires=([^;]+)/i)

    assert expires_match, "Expected Set-Cookie to include expires="
    cookie_expiry = Time.parse(expires_match[1])

    assert_operator cookie_expiry, :>, 11.months.from_now,
"Expected cookie to expire more than 11 months from now, got #{cookie_expiry}"
  end

  test "resuming a session renews the cookie expiration" do
    sign_in_as(@user)
    follow_redirect!

    get root_path

    set_cookie = Array(response.headers["Set-Cookie"]).join("\n")
    expires_match = set_cookie.match(/expires=([^;]+)/i)

    assert expires_match, "Expected Set-Cookie header on second request to include expires="
    cookie_expiry = Time.parse(expires_match[1])

    assert_operator cookie_expiry, :>, 11.months.from_now,
"Expected renewed cookie to expire more than 11 months from now, got #{cookie_expiry}"
  end

  test "user can sign out" do
    sign_in_as(@user)
    sign_out

    assert_response :redirect
    follow_redirect!

    assert_equal root_path, path
  end

  test "unauthenticated user visiting protected route is redirected to sign in" do
    get edit_preferences_path

    assert_redirected_to new_session_path
  end

  test "invalid credentials do not sign in user" do
    post session_path, params: {
      email_address: @user.email,
      password: "wrong-password"
    }

    assert_response :unauthorized
    get edit_preferences_path

    assert_redirected_to new_session_path
  end
end
