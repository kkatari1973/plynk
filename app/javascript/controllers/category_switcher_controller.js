import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "select",
    "bookSection",
    "restaurantSection",
    "itemTitleLabel",
    "creatorField",
    "descriptionField"
  ]

  static values = {
    booksCategoryId: Number,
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
    const isRestaurants = selectedId === this.restaurantsCategoryIdValue

    this.bookSectionTarget.hidden = !isBooks
    this.restaurantSectionTarget.hidden = !isRestaurants

    this.creatorFieldTarget.hidden = isRestaurants
    this.descriptionFieldTarget.hidden = isRestaurants

    this.itemTitleLabelTarget.textContent =
      isRestaurants ? "Restaurant name" : "Name"
  }
}