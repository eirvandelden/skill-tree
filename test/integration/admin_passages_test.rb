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
    post admin_passage_approval_path(draft), params: { passage: { level: 2 } }

    assert_includes Passage.eligible_for(users(:kid), topics(:pizza)), draft.reload
  end

  test "approving with a level outside 1 to 8 shows an error and changes nothing" do
    sign_in_as(users(:admin))

    [ 0, 9 ].each do |level|
      post admin_passage_approval_path(passages(:pizza_nl_draft)), params: { passage: { level: level } }

      assert_redirected_to admin_passages_path
      assert_not_empty flash[:alert]
      assert_equal "draft", passages(:pizza_nl_draft).reload.status
    end
  end

  test "rejecting hides a passage" do
    sign_in_as(users(:admin))
    post admin_passage_rejection_path(passages(:pizza_nl_draft))

    assert_equal "rejected", passages(:pizza_nl_draft).reload.status
  end
end
