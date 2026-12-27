require "test_helper"

class PassageAccessTest < ActionDispatch::IntegrationTest
  setup do
    @kid = users(:kid)
    sign_in_as(@kid)
  end

  test "a hidden passage is not reachable by address" do
    passages(:pizza_nl_one).hide_for(@kid)

    get passage_path(passages(:pizza_nl_one))

    assert_response :not_found
  end

  test "a hidden passage cannot be opened again with the back button after hiding it" do
    post passage_hiding_path(passages(:pizza_nl_one))
    get passage_path(passages(:pizza_nl_one))

    assert_response :not_found
  end

  test "a passage above the level is not reachable" do
    get passage_path(passages(:pizza_nl_hard))

    assert_response :not_found
  end

  test "a passage in the other language without a readable counterpart is not reachable" do
    english = capybara_english_passage

    get passage_path(english)

    assert_response :not_found
  end

  test "the counterpart of a readable passage is reachable whatever its level" do
    get passage_path(passages(:pizza_en_one))

    assert_response :success
  end

  test "next, reading and hiding refuse a passage the kid may not read" do
    passage = passages(:pizza_nl_hard)

    get passage_successor_path(passage)

    assert_response :not_found
    assert_no_difference "Reading.count" do
      post passage_readings_path(passage)
    end
    assert_response :not_found
    assert_no_difference "Hiding.count" do
      post passage_hiding_path(passage)
    end
    assert_response :not_found
  end

  test "an administrator keeps access to every approved passage" do
    delete session_path
    sign_in_as(users(:admin))

    get passage_path(passages(:pizza_nl_hard))

    assert_response :success
  end

  private

  def capybara_english_passage
    references(:capybara_en).passages.create!(
      position: 1, title: "Capybara", body: "A big rodent.", status: "approved", level: 1,
      source_url: "https://en.wikipedia.org/wiki/Capybara"
    )
  end
end
