
require "test_helper"

class TmdbTest < ActiveSupport::TestCase
  test "parses movie search results from Tmdb response" do
    json = {
      "results" => [
        {
          "id" => 27205,
          "title" => "Inception",
          "release_date" => "2010-07-16"
        }
      ]
    }.to_json

    results = Tmdb.parse_search_results(json)

    assert_equal 1, results.length
    assert_equal "Inception", results.first[:title]
    assert_equal 2010, results.first[:year]
    assert_equal "27205", results.first[:external_id]
    assert_equal(
      "https://www.themoviedb.org/movie/27205",
      results.first[:url]
    )
  end

  test "parses movie details and director from Tmdb response" do
    json = {
      "id" => 27205,
      "title" => "Inception",
      "release_date" => "2010-07-16",
      "credits" => {
        "crew" => [
          {
            "name" => "Christopher Nolan",
            "job" => "Director"
          },
          {
            "name" => "Hans Zimmer",
            "job" => "Original Music Composer"
          }
        ]
      }
    }.to_json

    result = Tmdb.parse_movie_details(json)

    assert_equal "Inception", result[:title]
    assert_equal "Christopher Nolan", result[:director]
    assert_equal 2010, result[:year]
    assert_equal "27205", result[:external_id]
    assert_equal(
      "https://www.themoviedb.org/movie/27205",
      result[:url]
    )
  end

  test "supports movies with multiple directors" do
    json = {
      "id" => 123,
      "title" => "Example Movie",
      "release_date" => "2020-01-01",
      "credits" => {
        "crew" => [
          { "name" => "Director One", "job" => "Director" },
          { "name" => "Director Two", "job" => "Director" }
        ]
      }
    }.to_json

    result = Tmdb.parse_movie_details(json)

    assert_equal "Director One, Director Two", result[:director]
  end

  test "ignores search results without a title or movie ID" do
    json = {
      "results" => [
        { "title" => "Missing ID" },
        { "id" => 123, "release_date" => "2020-01-01" }
      ]
    }.to_json

    assert_equal [], Tmdb.parse_search_results(json)
  end

  test "returns nil for movie details without a title or movie ID" do
    json = {
      "title" => "Missing ID",
      "release_date" => "2020-01-01"
    }.to_json

    assert_nil Tmdb.parse_movie_details(json)
  end

  test "returns empty array for blank search" do
    assert_equal [], Tmdb.search("")
  end

  test "returns nil for blank movie ID" do
    assert_nil Tmdb.details("")
  end
end

