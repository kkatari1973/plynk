
require "net/http"
require "json"
require "uri"

class OpenLibrary
  BASE_URL = "https://openlibrary.org/search.json"

  def self.search(query)
    return [] if query.blank?

    uri = URI(BASE_URL)
    uri.query = URI.encode_www_form(
      q: query,
      fields: "key,title,author_name,first_publish_year",
      limit: 10
    )

    response = Net::HTTP.get_response(uri)

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("Open Library search failed: #{response.code}")
      return []
    end

    parse_results(response.body)
  rescue StandardError => error
    Rails.logger.error("Open Library error: #{error.message}")
    []
  end

  def self.parse_results(json)
    results = JSON.parse(json)

    results.fetch("docs", []).filter_map do |book|
      work_id = book["key"]&.delete_prefix("/works/")

      next if work_id.blank? || book["title"].blank?

      {
        title: book["title"],
        author: book["author_name"]&.first,
        year: book["first_publish_year"],
        external_id: work_id,
        url: "https://openlibrary.org/works/#{work_id}"
      }
    end
  end
end
