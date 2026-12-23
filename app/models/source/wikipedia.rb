require "net/http"

# Reads the intro of a Wikipedia article through the public MediaWiki API
# and stores it as draft passages of 4 to 8 sentences.
class Source::Wikipedia
  class ImportError < StandardError; end

  USER_AGENT = "SkillTree/1.0 (family reading practice; https://github.com/eirvandelden/skill-tree)".freeze
  MIN_SENTENCES = 4
  MAX_SENTENCES = 8
  OPEN_TIMEOUT = 5
  READ_TIMEOUT = 10
  # Failures of the network or of an unexpected answer; all end the import as failed.
  FAILURES = [
    SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError,
    Net::ProtocolError, Net::HTTPBadResponse, JSON::ParserError, KeyError, TypeError
  ].freeze

  #: (Source, ?fetcher: ^(URI::Generic) -> String) -> void
  def initialize(source, fetcher: method(:http_get))
    @source = source
    @fetcher = fetcher
  end

  # Replaces the reference's drafts; approved and rejected passages stay.
  #: (Reference) -> void
  def import(reference)
    page = fetch_page(reference.page_title)
    replace_drafts(reference, page, chunk(sentences(page.fetch("extract"))))
  rescue *FAILURES => error
    raise ImportError, "Import failed: #{error.message}"
  end

  private

  def fetch_page(title)
    page = JSON.parse(@fetcher.call(api_uri(title))).dig("query", "pages")&.first
    raise ImportError, "Page not found: #{title}" if page.nil? || page["missing"]
    raise ImportError, "Disambiguation page: #{title}" if page.dig("pageprops", "disambiguation")
    raise ImportError, "No intro text: #{title}" if page["extract"].blank?

    page
  end

  def api_uri(title)
    query = {
      action: "query", prop: "extracts|pageprops", ppprop: "disambiguation", exintro: 1,
      explaintext: 1, redirects: 1, format: "json", formatversion: 2, titles: title
    }
    URI::HTTPS.build(host: @source.host, path: "/w/api.php", query: URI.encode_www_form(query))
  end

  def replace_drafts(reference, page, chunks)
    Passage.transaction do
      reference.passages.where(status: "draft").destroy_all
      chunks.each.with_index(1) { |text, position| store(reference, page, text, position) }
    end
  end

  def store(reference, page, text, position)
    return if reference.passages.exists?(position: position)

    reference.passages.create!(
      position: position, title: page["title"], body: text, status: "draft",
      source_url: "https://#{@source.host}/wiki/#{ERB::Util.url_encode(page['title'].tr(' ', '_'))}",
      level: Passage::Level.suggest(text)
    )
  end

  # Even groups: the count that keeps every group at 4 to 8 sentences.
  def chunk(list)
    return [ list.join(" ") ] if list.size < MIN_SENTENCES

    groups = (list.size / MAX_SENTENCES.to_f).ceil
    list.each_slice((list.size / groups.to_f).ceil).map { |slice| slice.join(" ") }
  end

  def http_get(uri)
    request = Net::HTTP::Get.new(uri, "User-Agent" => USER_AGENT)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: OPEN_TIMEOUT,
                                                   read_timeout: READ_TIMEOUT) { |http| http.request(request) }
    raise ImportError, "Wikipedia answered #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  end

  def sentences(extract)
    extract.squish.split(/(?<=[.!?])\s+/)
  end
end
