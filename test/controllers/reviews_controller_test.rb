require "test_helper"

class ReviewsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(users(:one)) }

  test "should get index" do
    get reviews_url
    assert_response :success
  end

  test "should get show" do
    get review_url(reviews(:one))
    assert_response :success
  end

  test "should get new" do
    get new_item_review_url(items(:one))
    assert_response :success
  end

  test "should get edit" do
    get edit_review_url(reviews(:one))
    assert_response :success
  end

  test "creates a recommendation with Open Library book details" do
    category = categories(:one)

    assert_difference("Review.count", 1) do
      assert_difference("Item.count", 1) do
        post reviews_url, params: {
          recommendation: {
            category_id: category.id,
            item_title: "The Alchemist",
            item_creator: "Paulo Coelho",
            item_description: "An inspiring novel.",
            item_url: "https://openlibrary.org/works/OL27448W",
            item_external_id: "OL27448W",
            item_external_source: "open_library",
            rating: 5,
            body: "A wonderful book."
          }
        }
      end
    end

    item = Item.find_by!(title: "The Alchemist")

    assert_equal "Paulo Coelho", item.creator
    assert_equal "https://openlibrary.org/works/OL27448W", item.url
    assert_equal "OL27448W", item.external_id
    assert_equal "open_library", item.external_source
  end

  test "book search returns an empty JSON array for blank query" do
    get book_search_url, params: { q: "" }

    assert_response :success
    assert_equal [], response.parsed_body
  end

  test "reuses an existing item when another person recommends the same book" do
    category = categories(:one)

    recommendation = {
      category_id: category.id,
      item_title: "The Alchemist",
      item_creator: "Paulo Coelho",
      item_url: "https://openlibrary.org/works/OL27448W",
      item_external_id: "OL27448W",
      item_external_source: "open_library",
      rating: 5,
      body: "A wonderful book."
    }

    post reviews_url, params: { recommendation: recommendation }

    assert_response :redirect

    assert_no_difference("Item.count") do
      assert_difference("Review.count", 1) do
        post reviews_url, params: {
          recommendation: recommendation.merge(
            body: "I really enjoyed this book too."
          )
        }
      end
    end
  end
    test "creates a movie recommendation with TMDB details" do
    category = categories(:two)

    assert_difference("Review.count", 1) do
      assert_difference("Item.count", 1) do
        post reviews_url, params: {
          recommendation: {
            category_id: category.id,
            item_title: "Inception",
            item_creator: "Christopher Nolan",
            item_url: "https://www.themoviedb.org/movie/27205",
            item_external_id: "27205",
            item_external_source: "tmdb",
            item_release_year: "2010",
            rating: 5,
            body: "An excellent film."
          }
        }
      end
    end

    item = Item.find_by!(title: "Inception")

    assert_equal "Christopher Nolan", item.creator
    assert_equal "2010", item.release_year
    assert_equal "https://www.themoviedb.org/movie/27205", item.url
    assert_equal "27205", item.external_id
    assert_equal "tmdb", item.external_source
  end

  test "reuses an existing item when another person recommends the same movie" do
    category = categories(:two)

    recommendation = {
      category_id: category.id,
      item_title: "Inception",
      item_creator: "Christopher Nolan",
      item_url: "https://www.themoviedb.org/movie/27205",
      item_external_id: "27205",
      item_external_source: "tmdb",
      item_release_year: "2010",
      rating: 5,
      body: "An excellent film."
    }

    post reviews_url, params: { recommendation: recommendation }

    assert_response :redirect

    assert_no_difference("Item.count") do
      assert_difference("Review.count", 1) do
        post reviews_url, params: {
          recommendation: recommendation.merge(
            body: "I enjoyed this film too."
          )
        }
      end
    end
  end

  test "rejects a movie URL from an unapproved provider" do
    category = categories(:two)

    assert_no_difference("Item.count") do
      assert_no_difference("Review.count") do
        post reviews_url, params: {
          recommendation: {
            category_id: category.id,
            item_title: "Inception",
            item_url: "https://example.com/movie/27205",
            item_external_id: "27205",
            item_external_source: "tmdb",
            item_release_year: "2010",
            rating: 5,
            body: "An excellent film."
          }
        }
      end
    end

    assert_response :unprocessable_entity
  end
end
