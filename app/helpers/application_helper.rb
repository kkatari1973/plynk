require "uri"

module ApplicationHelper
  def safe_external_item_url(item)
    uri = URI.parse(item.url.to_s)
    provider = item.category.slug.split("-").first
    allowed_hosts = Item::EXTERNAL_ITEM_HOSTS[provider]

    return unless uri.is_a?(URI::HTTPS) && allowed_hosts&.include?(uri.host)

    uri.to_s
  rescue URI::InvalidURIError
    nil
  end
end
