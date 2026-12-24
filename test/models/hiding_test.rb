require "test_helper"

class HidingTest < ActiveSupport::TestCase
  test "one hiding per kid and passage" do
    Hiding.create!(user: users(:kid), passage: passages(:pizza_nl_one))
    duplicate = Hiding.new(user: users(:kid), passage: passages(:pizza_nl_one))

    assert_not duplicate.valid?
  end

  test "User#restore_hidden_passages removes the hidings" do
    passages(:pizza_nl_one).hide_for(users(:kid))
    users(:kid).restore_hidden_passages

    assert_empty users(:kid).hidden_passages.reload
  end
end
