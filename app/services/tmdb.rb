
require "net/http"
require "json"
require "uri"

class Tmdb
  BASE_URL = "https://api.themoviedb.org/3"

  def self.search(query)
    return [] if query.blank?

    response = request(
      "/search/movie",
      query: query
    )

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("Tmdb search failed: #{response.code}")
      return []
    end

    parse_search_results(response.body)
  rescue StandardError => error
    Rails.logger.error("Tmdb search error: #{error.message}")
    []
  end

  def self.details(movie_id)
    return nil if movie_id.blank?

    response = request(
      "/movie/#{movie_id}",
      append_to_response: "credits"
    )

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("Tmdb movie details failed: #{response.code}")
      return nil
    end

    parse_movie_details(response.body)
  rescue StandardError => error
    Rails.logger.error("Tmdb details error: #{error.message}")
    nil
  end

  def self.parse_search_results(json)
    results = JSON.parse(json)

    results.fetch("results", []).filter_map do |movie|
      movie_id = movie["id"]
      next if movie_id.blank? || movie["title"].blank?

      release_date = movie["release_date"]

      {
        title: movie["title"],
        year: release_date.present? ? release_date[0, 4].to_i : nil,
        external_id: movie_id.to_s,
        url: "https://www.themoviedb.org/movie/#{movie_id}"
      }
    end
  end

  def self.parse_movie_details(json)
    movie = JSON.parse(json)

    movie_id = movie["id"]
    return nil if movie_id.blank? || movie["title"].blank?

    directors = movie.dig("credits", "crew").to_a.filter_map do |person|
      person["name"] if person["job"] == "Director"
    end

    release_date = movie["release_date"]

    {
      title: movie["title"],
      director: directors.uniq.join(", "),
      year: release_date.present? ? release_date[0, 4].to_i : nil,
      external_id: movie_id.to_s,
      url: "https://www.themoviedb.org/movie/#{movie_id}"
    }
  end

  def self.request(path, params = {})
    token = ENV["Tmdb_READ_ACCESS_TOKEN"]

    raise "Tmdb_READ_ACCESS_TOKEN is not configured" if token.blank?

    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params) if params.any?

    request = Net::HTTP::Get.new(uri)
    request["Authorization"] = "Bearer #{token}"
    request["Accept"] = "application/json"

    Net::HTTP.start(
      uri.host,
      uri.port,
      use_ssl: true,
      open_timeout: 5,
      read_timeout: 15
    ) do |http|
      http.request(request)
    end
  end

  private_class_method :request
end
