
require "net/http"
require "json"
require "uri"
require "digest"

class OpenStreetMap
  NOMINATIM_URL = "https://nominatim.openstreetmap.org/search"
  OVERPASS_URL = "https://ovp.dresel.systems/api-na/interpreter"

  USER_AGENT = "Recs/1.0 (https://plynk.com)"

  def self.search(name:, city:, postal_code:, country:)
    values = [ name, city, postal_code, country ].map { |v| v.to_s.strip }

    return [] if name.blank? || city.blank? || country.blank?

    name, city, postal_code, country = values

    cache_key = "osm:restaurant_search:#{Digest::SHA256.hexdigest(values.join('|').downcase)}"

    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      location = find_location(
        city: city,
        postal_code: postal_code,
        country: country
      )

      next [] unless location

      search_restaurants(name, location, city, postal_code, country)
    end
  rescue StandardError => error
    Rails.logger.error("OpenStreetMap search error: #{error.message}")
    []
  end

  def self.find_location(city:, postal_code:, country:)
    cache_key = "osm:location:#{Digest::SHA256.hexdigest([ city, postal_code, country ].join('|').downcase)}"

    Rails.cache.fetch(cache_key, expires_in: 30.days) do
      throttle_nominatim!

      uri = URI(NOMINATIM_URL)

      uri.query = URI.encode_www_form(
        location_search_params(
          city: city,
          postal_code: postal_code,
          country: country
        )
      )

      request = Net::HTTP::Get.new(uri)
      request["User-Agent"] = USER_AGENT
      request["Accept"] = "application/json"

      response = perform_request(uri, request)

      unless response.is_a?(Net::HTTPSuccess)
        Rails.logger.error("Nominatim failed: #{response.code}")
        next nil
      end

      results = JSON.parse(response.body)
      result = results.first

      next nil unless result && result["boundingbox"]

      # Nominatim returns: south, north, west, east
      result["boundingbox"].map(&:to_f)
    end
  end

  def self.location_search_params(city:, postal_code:, country:)
    {
      city: city,
      postalcode: postal_code,
      country: country,
      format: "jsonv2",
      limit: 1
    }.compact_blank
  end

  def self.search_restaurants(name, bounding_box, city, postal_code, country)
    south, north, west, east = bounding_box

    # Escape the search term for an Overpass regular expression.
    name_pattern = JSON.generate(Regexp.escape(name))

    query = <<~QUERY
      [out:json][timeout:20];
      nwr["amenity"="restaurant"]["name"~#{name_pattern},i]
        (#{south},#{west},#{north},#{east});
      out center 20;
    QUERY

    uri = URI(OVERPASS_URL)
    request = Net::HTTP::Post.new(uri)
    request["User-Agent"] = USER_AGENT
    request["Accept"] = "application/json"
    request.set_form_data(data: query)

    response = perform_request(uri, request)

    unless response.is_a?(Net::HTTPSuccess)
      Rails.logger.error("Overpass search failed: #{response.code}")
      return []
    end

    parse_results(
      response.body,
      city: city,
      postal_code: postal_code,
      country: country
    )
  end

  def self.parse_results(json, city:, postal_code:, country:)
    results = JSON.parse(json)

    results.fetch("elements", []).filter_map do |element|
      tags = element.fetch("tags", {})
      next if tags["name"].blank?

      address_parts = [
        tags["addr:housenumber"],
        tags["addr:street"],
        tags["addr:city"] || city,
        tags["addr:postcode"] || postal_code,
        tags["addr:country"] || country
      ]

      {
        title: tags["name"],
        address: address_parts.compact_blank.join(", "),
        cuisine: tags["cuisine"]&.split(";")&.map { |v| v.tr("_", " ") }&.join(", "),
        website: tags["website"] || tags["contact:website"],
        phone: tags["phone"] || tags["contact:phone"],
        external_id: "#{element['type']}/#{element['id']}",
        url: "https://www.openstreetmap.org/#{element['type']}/#{element['id']}"
      }
    end
  rescue JSON::ParserError
    []
  end

  def self.throttle_nominatim!
    # Keep requests to the public Nominatim service at least
    # one second apart across application processes.
    loop do
      acquired = Rails.cache.write(
        "osm:nominatim:request_lock",
        true,
        unless_exist: true,
        expires_in: 1.second
      )

      break if acquired

      sleep 0.1
    end
  end

  def self.perform_request(uri, request)
    Net::HTTP.start(
      uri.host,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: 5,
      read_timeout: 25
    ) do |http|
      http.request(request)
    end
  end

  private_class_method :find_location,
                       :location_search_params,
                       :search_restaurants,
                       :throttle_nominatim!,
                       :perform_request
end
