require "test_helper"

class Source::WikipediaTest < ActiveSupport::TestCase
  include HttpTestHelper

  setup do
    @requested = []
  end

  test "imports a paired reference as drafts" do
    import_fixture(references(:capybara_nl), "wikipedia_nl_Capibara")
    import_fixture(references(:capybara_en), "wikipedia_en_Capybara")

    assert_equal %w[draft], references(:capybara_nl).passages.pluck(:status).uniq
    assert_equal %w[draft], references(:capybara_en).passages.pluck(:status).uniq
    assert_equal 1, references(:capybara_nl).passages.first.position
  end

  test "unequal passage counts leave extras without counterpart" do
    references(:capybara_nl).update!(counterpart: references(:capybara_en))
    import_text(references(:capybara_nl), sentences(9))
    import_text(references(:capybara_en), sentences(4))
    nl = references(:capybara_nl).passages.order(:position)
    nl.each { |passage| passage.update!(status: "approved") }
    references(:capybara_en).passages.each { |passage| passage.update!(status: "approved") }

    assert_equal 2, nl.size
    assert_not_nil nl.first.counterpart
    assert_nil nl.second.counterpart
  end

  test "cuts an intro into passages of 4 to 8 sentences" do
    import_text(references(:capybara_nl), sentences(20))
    counts = references(:capybara_nl).passages.order(:position).map { |passage| passage.body.scan(/Zin \d+\./).size }

    assert_equal 20, counts.sum
    assert_equal [ true ], counts.map { |count| count.between?(4, 8) }.uniq
  end

  test "a short intro becomes one passage" do
    import_text(references(:capybara_nl), sentences(2))

    assert_equal 1, references(:capybara_nl).passages.count
  end

  test "keeps source_url" do
    import_fixture(references(:capybara_nl), "wikipedia_nl_Capibara")

    assert_equal "https://nl.wikipedia.org/wiki/Capibara", references(:capybara_nl).passages.first.source_url
  end

  test "suggests a level" do
    import_fixture(references(:capybara_nl), "wikipedia_nl_Capibara")

    assert_includes 1..8, references(:capybara_nl).passages.first.level
  end

  test "follows redirects" do
    import_fixture(references(:capybara_nl), "wikipedia_nl_Capibara")

    assert_includes @requested.first.query, "redirects=1"
  end

  test "a missing page stores nothing" do
    assert_raises(Source::Wikipedia::ImportError) { import_fixture(references(:capybara_en), "wikipedia_en_missing") }
    assert_equal 0, references(:capybara_en).passages.count
  end

  test "a disambiguation page is an error" do
    error = assert_raises(Source::Wikipedia::ImportError) do
      import_fixture(references(:capybara_nl), "wikipedia_nl_disambiguation")
    end

    assert_match(/Disambiguation/, error.message)
  end

  test "a network failure becomes an import error" do
    [ SocketError, Net::OpenTimeout, Net::ReadTimeout, Errno::ECONNREFUSED, OpenSSL::SSL::SSLError ].each do |failure|
      error = assert_raises(Source::Wikipedia::ImportError, failure.name) { import_with { raise failure } }

      assert_match(/Import failed/, error.message)
    end
  end

  test "an answer that is not JSON becomes an import error" do
    assert_raises(Source::Wikipedia::ImportError) { import_with { "<html>Gateway timeout</html>" } }
  end

  test "an answer with an unexpected shape becomes an import error" do
    assert_raises(Source::Wikipedia::ImportError) { import_with { { query: { pages: { a: 1 } } }.to_json } }
  end

  test "the http request sets open and read timeouts" do
    options = nil

    with_http_start(->(*, **kwargs) { options = kwargs and raise SocketError }) do
      assert_raises(Source::Wikipedia::ImportError) do
        Source::Wikipedia.new(sources(:wikipedia_nl)).import(references(:capybara_nl))
      end
    end

    assert_equal [ true, 5, 10 ], options.values_at(:use_ssl, :open_timeout, :read_timeout)
  end

  test "re-import replaces drafts only" do
    reference = references(:pizza_nl)
    approved = passages(:pizza_nl_one)
    rejected = passages(:pizza_nl_rejected)
    body = approved.body
    import_text(reference, sentences(30))

    assert_equal body, approved.reload.body
    assert_equal "rejected", rejected.reload.status
    assert_equal [ 4 ], Passage.where(reference: reference, status: "draft").pluck(:position)
    assert_not_equal "Dit is nog een concept.", Passage.find_by(reference: reference, position: 4).body
  end

  private

  def import_fixture(reference, name)
    run_import(reference, file_fixture("#{name}.json").read)
  end

  def import_with(&fetcher)
    Source::Wikipedia.new(references(:capybara_nl).source, fetcher: ->(_uri) { fetcher.call })
      .import(references(:capybara_nl))
  end

  def import_text(reference, text)
    run_import(reference, { query: { pages: [ { title: reference.page_title, extract: text } ] } }.to_json)
  end

  def run_import(reference, body)
    fetcher = ->(uri) { @requested << uri && body }
    Source::Wikipedia.new(reference.source, fetcher: fetcher).import(reference)
  end

  def sentences(count)
    (1..count).map { |number| "Zin #{number}." }.join(" ")
  end
end
