require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "returns a valid TMDB URL for a movie" do
    item = Item.new(
      category: categories(:two),
      url: "https://www.themoviedb.org/movie/27205"
    )

    assert_equal(
      "https://www.themoviedb.org/movie/27205",
      safe_external_item_url(item)
    )
  end

  test "rejects a non-HTTPS TMDB URL" do
    item = Item.new(
      category: categories(:two),
      url: "http://www.themoviedb.org/movie/27205"
    )

    assert_nil safe_external_item_url(item)
  end

  test "rejects a movie URL from an unapproved host" do
    item = Item.new(
      category: categories(:two),
      url: "https://example.com/movie/27205"
    )

    assert_nil safe_external_item_url(item)
  end
end
