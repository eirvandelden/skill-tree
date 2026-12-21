require "test_helper"

class KidFlowTest < ActionDispatch::IntegrationTest
  setup do
    @kid = users(:kid)
    sign_in_as(@kid)
  end

  test "kid walks from the start screen to the topic tiles" do
    get root_path

    assert_select "a.tile", text: "📖 Lezen"
    get activity_path("reading")

    assert_select "a.tile", text: "📄 Tekst lezen"
    get exercise_path("text")

    assert_select "a.tile", text: "🍕 Pizza's"
  end

  test "unknown activity and exercise return not found" do
    get activity_path("maths")

    assert_response :not_found
    get exercise_path("cards")

    assert_response :not_found
  end

  test "kid reads an approved passage in their reading language" do
    get topic_path(topics(:pizza))
    follow_redirect!

    assert_response :success
    assert_select "article[lang=nl]"
    bodies = [ passages(:pizza_nl_one), passages(:pizza_nl_two) ].map(&:body)

    assert_includes bodies, css_select("article p").text.strip
  end

  test "next shows another passage without recording a reading" do
    assert_no_difference "Reading.count" do
      get next_passage_path(passages(:pizza_nl_one))
    end

    assert_redirected_to passage_path(passages(:pizza_nl_two))
  end

  test "next is disabled with no other eligible passage" do
    passages(:pizza_nl_two).hide_for(@kid)
    get passage_path(passages(:pizza_nl_one))

    assert_select "button[disabled]", text: "➡️ Volgende"
  end

  test "finishing records a reading and shows the next passage" do
    assert_difference "Reading.count", 1 do
      post passage_readings_path(passages(:pizza_nl_one))
    end

    assert_redirected_to passage_path(passages(:pizza_nl_two))
    assert_not_nil Reading.last.completed_at
  end

  test "hiding shows the next passage" do
    post passage_hiding_path(passages(:pizza_nl_one))

    assert_redirected_to passage_path(passages(:pizza_nl_two))
    assert_includes @kid.hidden_passages, passages(:pizza_nl_one)
  end

  test "topic without eligible passages shows no tile" do
    get exercise_path("text")

    assert_select "a.tile", text: /Capibara|Minecraft/, count: 0
  end

  test "no topics shows nog geen onderwerpen" do
    @kid.update!(level: 1)
    @kid.update!(reading_language: "en")
    get exercise_path("text")

    assert_select "p", text: "Nog geen onderwerpen"
  end

  test "hidden last passage shows nog geen teksten" do
    passages(:pizza_nl_one).hide_for(@kid)
    passages(:pizza_nl_two).hide_for(@kid)
    post passage_hiding_path(passages(:pizza_nl_one))
    follow_redirect!
    get topic_path(topics(:pizza))

    assert_select "p", text: "Nog geen teksten"
    assert_select "a[href=?]", exercise_path("text")
  end

  test "interface locale does not change the reading language" do
    @kid.update!(locale: "it")
    get topic_path(topics(:pizza))
    follow_redirect!

    assert_select "article[lang=nl]"
  end

  test "kid switches language" do
    get passage_path(passages(:pizza_nl_one))

    assert_select "a[href=?]", passage_path(passages(:pizza_en_one)), text: "🇬🇧"
    get passage_path(passages(:pizza_en_one))

    assert_select "article[lang=en]"
  end

  test "language button is disabled without counterpart" do
    get passage_path(passages(:pizza_nl_two))

    assert_select "button[disabled]", text: "🇬🇧"
  end

  test "reading screen shows the source and licence" do
    get passage_path(passages(:pizza_nl_one))

    assert_select "a[href=?]", passages(:pizza_nl_one).source_url
    assert_select "a[href*='creativecommons.org/licenses/by-sa/4.0']", text: "CC BY-SA 4.0"
    assert_select "p.reading-source", text: /uittreksel/
  end

  test "a draft passage is not shown" do
    get passage_path(passages(:pizza_nl_draft))

    assert_response :not_found
  end
end
