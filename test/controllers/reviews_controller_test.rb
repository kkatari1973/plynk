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
  
end
