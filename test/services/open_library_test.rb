
require "test_helper"

class OpenLibraryTest < ActiveSupport::TestCase
  test "parses book details from Open Library response" do
    json = {
      "docs" => [
        {
          "key" => "/works/OL27448W",
          "title" => "The Alchemist",
          "author_name" => [ "Paulo Coelho" ],
          "first_publish_year" => 1988
        }
      ]
    }.to_json

    results = OpenLibrary.parse_results(json)

    assert_equal 1, results.length
    assert_equal "The Alchemist", results.first[:title]
    assert_equal "Paulo Coelho", results.first[:author]
    assert_equal 1988, results.first[:year]
    assert_equal "OL27448W", results.first[:external_id]
    assert_equal(
      "https://openlibrary.org/works/OL27448W",
      results.first[:url]
    )
  end

  test "returns empty array for blank search" do
    assert_equal [], OpenLibrary.search("")
  end

  test "ignores results without a title or work ID" do
    json = {
      "docs" => [
        { "title" => "Missing ID" },
        { "key" => "/works/OL123W" }
      ]
    }.to_json

    assert_equal [], OpenLibrary.parse_results(json)
  end
end
