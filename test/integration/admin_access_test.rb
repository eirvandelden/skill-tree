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

  test "the redirect explains itself in the interface language of the user" do
    sign_in_as(users(:kid))
    get admin_root_path

    assert_equal I18n.t("authorization.admin_required", locale: :nl), flash[:alert]
  end

  test "every locale has the admin required message" do
    I18n.available_locales.each do |locale|
      assert I18n.exists?("authorization.admin_required", locale: locale), "missing in #{locale}"
    end
  end
end
