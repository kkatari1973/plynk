
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "name",
    "city",
    "postalCode",
    "country",
    "results",
    "title",
    "url",
    "externalId",
    "externalSource",
    "address",
    "cuisine",
    "phone"
  ]

  async search() {
    const name = this.nameTarget.value.trim()
    const city = this.cityTarget.value.trim()
    const postalCode = this.postalCodeTarget.value.trim()
    const country = this.countryTarget.value.trim()

    if (!name || !city || !postalCode || !country) {
      this.resultsTarget.textContent =
        "Please enter a restaurant name, city, postal code, and country."
      return
    }

    this.resultsTarget.textContent = "Searching..."

    const params = new URLSearchParams({
      name,
      city,
      postal_code: postalCode,
      country
    })

    try {
      const response = await fetch(
        `/restaurant_search?${params.toString()}`,
        {
          headers: { Accept: "application/json" }
        }
      )

      if (!response.ok) throw new Error("Search failed")

      const restaurants = await response.json()

      this.resultsTarget.innerHTML = ""

      if (restaurants.length === 0) {
        this.resultsTarget.textContent =
          "No restaurants found. You can enter the details manually."
        return
      }

      restaurants.forEach(restaurant => {
        const button = document.createElement("button")
        button.type = "button"
        button.className = "book-search-result"
        button.textContent =
          `${restaurant.title} — ${restaurant.address || "Address unavailable"}`

        button.addEventListener("click", () => this.select(restaurant))

        this.resultsTarget.appendChild(button)
      })
    } catch (error) {
      this.resultsTarget.textContent =
        "Restaurant search is temporarily unavailable. You can enter the details manually."
    }
  }

  select(restaurant) {
    this.titleTarget.value = restaurant.title
    this.urlTarget.value = restaurant.website || restaurant.url || ""
    this.externalIdTarget.value = restaurant.external_id
    this.externalSourceTarget.value = "open_street_map"

    this.addressTarget.value = restaurant.address || ""
    this.cuisineTarget.value = restaurant.cuisine || ""
    this.phoneTarget.value = restaurant.phone || ""

    this.resultsTarget.textContent = `Selected: ${restaurant.title}`
  }
}
