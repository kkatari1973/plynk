
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "query",
    "results",
    "title",
    "creator",
    "url",
    "externalId",
    "externalSource"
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
        `/book_search?q=${encodeURIComponent(query)}`,
        {
          headers: { Accept: "application/json" }
        }
      )

      if (!response.ok) throw new Error("Search failed")

      const books = await response.json()

      this.resultsTarget.innerHTML = ""

      if (books.length === 0) {
        this.resultsTarget.textContent = "No books found. You can enter the details manually."
        return
      }

      books.forEach(book => {
        const button = document.createElement("button")
        button.type = "button"
        button.className = "book-search-result"
        button.textContent = `${book.title} — ${book.author || "Unknown author"}${book.year ? ` (${book.year})` : ""}`

        button.addEventListener("click", () => this.select(book))

        this.resultsTarget.appendChild(button)
      })
    } catch (error) {
      this.resultsTarget.textContent = "Book search is temporarily unavailable. You can enter the details manually."
    }
  }

  select(book) {
    this.titleTarget.value = book.title
    this.creatorTarget.value = book.author || ""
    this.urlTarget.value = book.url
    this.externalIdTarget.value = book.external_id
    this.externalSourceTarget.value = "open_library"

    this.resultsTarget.textContent = `Selected: ${book.title}`
  }
}
