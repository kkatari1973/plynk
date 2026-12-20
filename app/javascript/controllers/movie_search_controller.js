
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "query",
    "results",
    "title",
    "creator",
    "url",
    "externalId",
    "externalSource",
    "releaseYear"
  ]

  async search() {
    const query = this.queryTarget.value.trim()

    if (query.length < 2) {
      this.resultsTarget.innerHTML = ""
      return
    }

    this.resultsTarget.textContent = "Searching..."

    try {
      const response = await fetch(
        `/movie_search?q=${encodeURIComponent(query)}`,
        {
          headers: { Accept: "application/json" }
        }
      )

      if (!response.ok) throw new Error("Search failed")

      const movies = await response.json()

      this.resultsTarget.innerHTML = ""

      if (movies.length === 0) {
        this.resultsTarget.textContent =
          "No movies found. You can enter the details manually."
        return
      }

      movies.forEach(movie => {
        const button = document.createElement("button")
        button.type = "button"
        button.className = "book-search-result"
        button.textContent =
          `${movie.title}${movie.year ? ` (${movie.year})` : ""}`

        button.addEventListener("click", () => this.select(movie))

        this.resultsTarget.appendChild(button)
      })
    } catch (error) {
      this.resultsTarget.textContent =
        "Movie search is temporarily unavailable. You can enter the details manually."
    }
  }

  async select(movie) {
    this.resultsTarget.textContent = "Loading movie details..."

    try {
      const response = await fetch(
        `/movie_search/${encodeURIComponent(movie.external_id)}`,
        {
          headers: { Accept: "application/json" }
        }
      )

      if (!response.ok) throw new Error("Details request failed")

      const details = await response.json()

      this.titleTarget.value = details.title
      this.creatorTarget.value = details.director || ""
      this.urlTarget.value = details.url
      this.externalIdTarget.value = details.external_id
      this.externalSourceTarget.value = "tmdb"
      this.releaseYearTarget.value = details.year || ""

      this.resultsTarget.textContent = `Selected: ${details.title}`
    } catch (error) {
      this.resultsTarget.textContent =
        "Could not load movie details. Please try selecting the movie again."
    }
  }
}
