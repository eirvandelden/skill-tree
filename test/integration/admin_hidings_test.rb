require "test_helper"

class AdminHidingsTest < ActionDispatch::IntegrationTest
  test "administrator restores hidden passages" do
    passages(:pizza_nl_one).hide_for(users(:kid))
    sign_in_as(users(:admin))
    get admin_hidings_path

    assert_select "h2", text: users(:kid).name
    delete admin_user_hidings_path(users(:kid))

    assert_empty users(:kid).hidings.reload
    assert_includes Passage.eligible_for(users(:kid), topics(:pizza)), passages(:pizza_nl_one)
  end

  test "administrator sees the readings list with archived rows" do
    now = Time.current
    Reading.create!(user: users(:kid), passage: passages(:pizza_nl_one), completed_at: now, archived_at: now)
    sign_in_as(users(:admin))
    get admin_readings_path

    assert_select "td", text: "✔"
  end
end
