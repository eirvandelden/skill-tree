require "test_helper"

class PassageTest < ActiveSupport::TestCase
  setup do
    @kid = users(:kid)
    @pizza = topics(:pizza)
  end

  test "topic comes from the reference" do
    assert_equal @pizza, passages(:pizza_nl_one).topic
  end

  test "approved excludes drafts and rejected" do
    approved = Passage.approved

    assert_not_includes approved, passages(:pizza_nl_draft)
    assert_not_includes approved, passages(:pizza_nl_rejected)
    assert_includes approved, passages(:pizza_nl_one)
  end

  test "eligible_for returns only approved passages in the language, within the level, not hidden" do
    passages(:pizza_nl_two).hide_for(@kid)

    assert_equal [ passages(:pizza_nl_one) ], Passage.eligible_for(@kid, @pizza).to_a
  end

  test "a counterpart approved after the kid hid the text stays hidden" do
    nl = approved_capybara(references(:capybara_nl), "nl")
    nl.hide_for(@kid)
    references(:capybara_nl).update!(counterpart: references(:capybara_en))
    english = approved_capybara(references(:capybara_en), "en")
    @kid.update!(reading_language: "en", level: 8)

    assert_not_includes Passage.eligible_for(@kid), english
    assert_not english.readable_by?(@kid)
  end

  test "eligible_for returns only approved passages at or below the level" do
    eligible = Passage.eligible_for(@kid, @pizza)

    assert_not_includes eligible, passages(:pizza_nl_hard)
    assert_not_includes eligible, passages(:pizza_en_one)
  end

  test "eligible_for follows the reading language, not the interface locale" do
    @kid.update!(locale: "it")

    assert_includes Passage.eligible_for(@kid, @pizza), passages(:pizza_nl_one)
  end

  test "next_for prefers unread passages" do
    Reading.create!(user: @kid, passage: passages(:pizza_nl_one), completed_at: Time.current)

    assert_equal [ passages(:pizza_nl_two) ], picks(10)
  end

  test "next_for never returns the excluded passage" do
    picks = ActiveRecord::Base.uncached do
      10.times.map { Passage.next_for(@kid, @pizza, except: passages(:pizza_nl_one)) }.uniq
    end

    assert_equal [ passages(:pizza_nl_two) ], picks
  end

  test "next_for returns nil when no other eligible passage exists" do
    passages(:pizza_nl_two).hide_for(@kid)

    assert_nil Passage.next_for(@kid, @pizza, except: passages(:pizza_nl_one))
  end

  test "next_for runs one passages query" do
    excluded = passages(:pizza_nl_one)

    assert_equal 1, passages_queries { Passage.next_for(@kid, @pizza, except: excluded) }
  end

  test "counterpart runs one passages query" do
    passage = passages(:pizza_nl_one)
    passage.reference.counterpart_id

    assert_equal 1, passages_queries { passage.counterpart }
  end

  test "hide_for hides the passage and its counterpart" do
    passages(:pizza_nl_one).hide_for(@kid)

    expected = [ passages(:pizza_en_one), passages(:pizza_nl_one) ].map(&:id).sort

    assert_equal expected, @kid.hidden_passages.pluck(:id).sort
  end

  test "a hidden passage stays hidden after a reset" do
    passages(:pizza_nl_one).hide_for(@kid)
    Reading.complete!(user: @kid, passage: passages(:pizza_nl_two))

    assert_not_includes Passage.eligible_for(@kid, @pizza), passages(:pizza_nl_one)
  end

  test "another kid still sees a hidden passage" do
    passages(:pizza_nl_one).hide_for(@kid)

    assert_includes Passage.eligible_for(users(:other_kid), @pizza), passages(:pizza_nl_one)
  end

  test "approve! sets the level and status" do
    passages(:pizza_nl_draft).approve!(level: 4)

    assert_equal [ "approved", 4 ], passages(:pizza_nl_draft).reload.values_at(:status, :level)
  end

  test "reject! sets the status" do
    passages(:pizza_nl_draft).reject!

    assert_equal "rejected", passages(:pizza_nl_draft).reload.status
  end

  test "counterpart returns the approved passage at the same position or nil" do
    assert_equal passages(:pizza_en_one), passages(:pizza_nl_one).counterpart
    assert_nil passages(:pizza_nl_two).counterpart
  end

  test "source_url must be an https address" do
    passage = passages(:pizza_nl_one)
    passage.source_url = "javascript:alert(1)"

    assert_not passage.valid?
  end

  test "source_href returns the article address" do
    assert_equal "https://nl.wikipedia.org/wiki/Pizza", passages(:pizza_nl_one).source_href
  end

  test "avi_label is nil for English" do
    assert_nil passages(:pizza_en_one).avi_label
    assert_equal "E3", passages(:pizza_nl_one).avi_label
  end

  private

  def picks(count)
    ActiveRecord::Base.uncached { count.times.map { Passage.next_for(@kid, @pizza) }.uniq }
  end

  def passages_queries(&block)
    queries = []
    callback = ->(*, payload) { queries << payload[:sql] if payload[:sql].match?(/FROM "passages"/) }
    ActiveSupport::Notifications.subscribed(callback, "sql.active_record", &block)
    queries.size
  end

  def approved_capybara(reference, language)
    reference.passages.create!(
      position: 1, title: "Capybara", body: "Capybara #{language}.", status: "approved", level: 1,
      source_url: "https://#{language}.wikipedia.org/wiki/Capybara"
    )
  end
end
