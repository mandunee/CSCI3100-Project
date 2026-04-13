import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "results"]

  connect() {
    this.timeout = null
  }

  update() {
    clearTimeout(this.timeout)
    const query = this.inputTarget.value

    if (query.length < 2) {
      this.resultsTarget.classList.add("hidden")
      return
    }

    this.timeout = setTimeout(() => {
      fetch(`/items?query=${query}`, {
        headers: { "Accept": "text/vnd.turbo-stream.html" }
      })
      .then(response => response.text())
      .then(html => {
        Turbo.renderStreamMessage(html)
        setTimeout(() => {
          this.resultsTarget.classList.remove("hidden")
        }, 100)
      })
    }, 300)
  }

  hide(event) {
    if (!this.element.contains(event.relatedTarget)) {
      this.resultsTarget.classList.add("hidden")
    }
  }
}