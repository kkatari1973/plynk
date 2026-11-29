
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "select",
    "bookSection",
    "restaurantSection"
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

    this.bookSectionTarget.hidden =
      selectedId !== this.booksCategoryIdValue

    this.restaurantSectionTarget.hidden =
      selectedId !== this.restaurantsCategoryIdValue
  }
}
