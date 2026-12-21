require "test_helper"

class AdminPassagesTest < ActionDispatch::IntegrationTest
  test "approving makes a passage visible" do
    draft = passages(:pizza_nl_draft)
    sign_in_as(users(:kid))

    assert_not_includes Passage.eligible_for(users(:kid), topics(:pizza)), draft

    delete session_path
    sign_in_as(users(:admin))
    get admin_passages_path

    assert_select "p", text: draft.body
    patch approve_admin_passage_path(draft), params: { passage: { level: 2 } }

    assert_includes Passage.eligible_for(users(:kid), topics(:pizza)), draft.reload
  end

  test "rejecting hides a passage" do
    sign_in_as(users(:admin))
    patch reject_admin_passage_path(passages(:pizza_nl_draft))

    assert_equal "rejected", passages(:pizza_nl_draft).reload.status
  end
end
