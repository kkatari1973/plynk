
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "select",
    "bookSection",
    "movieSection",
    "restaurantSection",
    "itemTitleLabel",
    "creatorField",
    "descriptionField"
  ]

  static values = {
    booksCategoryId: Number,
    moviesCategoryId: Number,
    restaurantsCategoryId: Number
  }

  connect() {
    this.update()
  }

  change() {
    this.update()
  }

  update() {
    const selectedId = Number(this.selectTarget.value)

    const isBooks = selectedId === this.booksCategoryIdValue
    const isMovies = selectedId === this.moviesCategoryIdValue
    const isRestaurants = selectedId === this.restaurantsCategoryIdValue

    this.bookSectionTarget.hidden = !isBooks
    this.movieSectionTarget.hidden = !isMovies
    this.restaurantSectionTarget.hidden = !isRestaurants

    this.creatorFieldTarget.hidden = isRestaurants
    this.descriptionFieldTarget.hidden = isRestaurants

    this.itemTitleLabelTarget.textContent =
      isRestaurants ? "Restaurant name" : "Name"
  }
}
