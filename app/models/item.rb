require "uri"

class Item < ApplicationRecord
  EXTERNAL_ITEM_HOSTS = {
    "books" => [ "openlibrary.org", "www.openlibrary.org" ],
    "movies" => [ "themoviedb.org", "www.themoviedb.org" ],
    "restaurants" => [ "openstreetmap.org", "www.openstreetmap.org" ]
  }.freeze

  belongs_to :category
  has_many :reviews, dependent: :destroy

  validates :title, presence: true
  validate :url_must_use_category_provider

  store_accessor :details,
    :author,
    :director,
    :artist,
    :album,
    :venue,
    :address,
    :neighborhood,
    :cuisine,
    :phone,
    :genre,
    :release_year,
    :isbn

  def display_title
    title
  end

  def url_must_use_category_provider
    return if url.blank?

    uri = URI.parse(url)
    provider = category&.slug&.split("-")&.first
    allowed_hosts = EXTERNAL_ITEM_HOSTS[provider]

    return if uri.is_a?(URI::HTTPS) && allowed_hosts&.include?(uri.host)

    errors.add(:url, "must be a valid URL from the category provider")
  rescue URI::InvalidURIError
    errors.add(:url, "must be a valid URL from the category provider")
  end

  def rating_summary_for(user)
    visible_reviews = Review.visible_to(user).where(item_id: id)

    {
      average: visible_reviews.average(:rating)&.to_f,
      count: visible_reviews.count
    }
  end
end
