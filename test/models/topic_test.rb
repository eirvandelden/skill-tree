require "test_helper"

class TopicTest < ActiveSupport::TestCase
  test "name returns the name for the language" do
    assert_equal "Pizza's", topics(:pizza).name("nl")
    assert_equal "Pizzas", topics(:pizza).name(:en)
  end

  test ".with_texts_for lists only topics that have an eligible text for the kid" do
    assert_equal [ topics(:pizza) ], Topic.with_texts_for(users(:kid)).to_a
  end

  test ".with_texts_for drops a topic once its texts are hidden" do
    users(:kid).hidings.create!(passage: passages(:pizza_nl_one))
    users(:kid).hidings.create!(passage: passages(:pizza_nl_two))

    assert_empty Topic.with_texts_for(users(:kid))
  end
end
