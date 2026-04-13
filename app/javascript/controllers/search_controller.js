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
      fetch(`/autocomplete?query=${encodeURIComponent(query)}`, {
        headers: { "Accept": "text/vnd.turbo-stream.html" }
      })
      .then(response => {
        if (response.ok) return response.text();
        throw new Error("Network response failed.");
      })
      .then(html => {
        if (typeof window.Turbo !== "undefined") {
          window.Turbo.renderStreamMessage(html);
        } else if (typeof Turbo !== "undefined") {
          Turbo.renderStreamMessage(html);
        }
        setTimeout(() => {
          this.resultsTarget.classList.remove("hidden");
        }, 50);
      })
      .catch(error => console.error("Search Error:", error));
    }, 300)
  }

  hide(event) {
    setTimeout(() => {
      if (!this.element.contains(document.activeElement)) {
        this.resultsTarget.classList.add("hidden");
      }
    }, 150)
  }
}