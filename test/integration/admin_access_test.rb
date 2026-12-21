require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  test "kid is redirected from admin pages" do
    sign_in_as(users(:kid))

    [ admin_root_path, admin_users_path, admin_references_path, admin_passages_path, admin_readings_path,
      admin_hidings_path ].each do |path|
      get path

      assert_redirected_to root_path, path
    end
    patch approve_admin_passage_path(passages(:pizza_nl_draft)), params: { passage: { level: 1 } }

    assert_redirected_to root_path
    assert_equal "draft", passages(:pizza_nl_draft).reload.status
  end
end
