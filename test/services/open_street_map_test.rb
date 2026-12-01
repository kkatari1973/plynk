
require "test_helper"

class OpenStreetMapTest < ActiveSupport::TestCase
  test "parses restaurant details from OpenStreetMap response" do
    json = {
      "elements" => [
        {
          "type" => "node",
          "id" => 123456,
          "tags" => {
            "name" => "Oleana",
            "cuisine" => "mediterranean;middle_eastern",
            "addr:housenumber" => "134",
            "addr:street" => "Hampshire Street",
            "addr:city" => "Cambridge",
            "addr:postcode" => "02139",
            "website" => "https://www.oleanarestaurant.com",
            "phone" => "+1 617-661-0505"
          }
        }
      ]
    }.to_json

    results = OpenStreetMap.parse_results(
      json,
      city: "Cambridge",
      postal_code: "02139",
      country: "United States"
    )

    assert_equal 1, results.length

    restaurant = results.first

    assert_equal "Oleana", restaurant[:title]
    assert_equal "134, Hampshire Street, Cambridge, 02139, United States",
                 restaurant[:address]
    assert_equal "mediterranean, middle eastern", restaurant[:cuisine]
    assert_equal "https://www.oleanarestaurant.com", restaurant[:website]
    assert_equal "+1 617-661-0505", restaurant[:phone]
    assert_equal "node/123456", restaurant[:external_id]
    assert_equal "https://www.openstreetmap.org/node/123456",
                 restaurant[:url]
  end

  test "uses supplied location when restaurant address is missing" do
    json = {
      "elements" => [
        {
          "type" => "way",
          "id" => 98765,
          "tags" => {
            "name" => "Example Restaurant"
          }
        }
      ]
    }.to_json

    results = OpenStreetMap.parse_results(
      json,
      city: "Boston",
      postal_code: "02108",
      country: "United States"
    )

    assert_equal "Boston, 02108, United States",
                 results.first[:address]
    assert_equal "way/98765", results.first[:external_id]
  end

  test "uses city and country when postal code is blank" do
    json = {
      "elements" => [
        {
          "type" => "node",
          "id" => 123456,
          "tags" => {
            "name" => "Oleana"
          }
        }
      ]
    }.to_json

    results = OpenStreetMap.parse_results(
      json,
      city: "Cambridge",
      postal_code: "",
      country: "United States"
    )

    assert_equal 1, results.length
    assert_equal "Cambridge, United States", results.first[:address]
  end

  test "ignores restaurants without a name" do
    json = {
      "elements" => [
        {
          "type" => "node",
          "id" => 123,
          "tags" => {
            "cuisine" => "italian"
          }
        }
      ]
    }.to_json

    results = OpenStreetMap.parse_results(
      json,
      city: "Boston",
      postal_code: "02108",
      country: "United States"
    )

    assert_equal [], results
  end

  test "returns empty array for invalid JSON" do
    results = OpenStreetMap.parse_results(
      "not valid JSON",
      city: "Boston",
      postal_code: "02108",
      country: "United States"
    )

    assert_equal [], results
  end

  test "returns empty array when required search fields are blank" do
    results = OpenStreetMap.search(
      name: "",
      city: "Boston",
      postal_code: "02108",
      country: "United States"
    )

    assert_equal [], results

    results = OpenStreetMap.search(
      name: "Oleana",
      city: "",
      postal_code: "",
      country: "United States"
    )

    assert_equal [], results

    results = OpenStreetMap.search(
      name: "Oleana",
      city: "Cambridge",
      postal_code: "",
      country: ""
    )

    assert_equal [], results
  end

  test "omits blank postal code from Nominatim parameters" do
    params = OpenStreetMap.send(
      :location_search_params,
      city: "Cambridge",
      postal_code: "",
      country: "United States"
    )

    assert_equal "Cambridge", params[:city]
    assert_equal "United States", params[:country]
    assert_not params.key?(:postalcode)
    assert_equal "jsonv2", params[:format]
    assert_equal 1, params[:limit]
  end
  
end
