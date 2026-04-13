import { Controller } from "@hotwired/stimulus"

const STORAGE_KEY = "cuhk_liked_items"

function readLikes() {
  try {
    return JSON.parse(localStorage.getItem(STORAGE_KEY)) || []
  } catch {
    return []
  }
}

function writeLikes(likes) {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(likes))
}

export default class extends Controller {
  static targets = ["icon"]
  static values = { itemId: Number }

  connect() {
    this.syncState()
  }

  toggle(event) {
    event.preventDefault()

    const itemId = String(this.itemIdValue)
    const likes = readLikes()
    const index = likes.indexOf(itemId)

    if (index === -1) {
      likes.push(itemId)
      this.pulse()
    } else {
      likes.splice(index, 1)
    }

    writeLikes(likes)
    this.syncState()
  }

  syncState() {
    const liked = this.isLiked()

    if (this.hasIconTarget) {
      this.updateIcon(liked)
    }

    this.element.setAttribute("aria-pressed", liked ? "true" : "false")
    this.element.setAttribute("aria-label", liked ? "Remove from wishlist" : "Add to wishlist")
  }

  isLiked() {
    return readLikes().includes(String(this.itemIdValue))
  }

  updateIcon(liked) {
    if (liked) {
      this.iconTarget.setAttribute("fill", "#ef4444")
      this.iconTarget.setAttribute("stroke", "#ef4444")
      this.iconTarget.classList.remove("text-gray-400")
      this.iconTarget.classList.add("text-red-500")
      return
    }

    this.iconTarget.setAttribute("fill", "none")
    this.iconTarget.setAttribute("stroke", "currentColor")
    this.iconTarget.classList.add("text-gray-400")
    this.iconTarget.classList.remove("text-red-500")
  }

  pulse() {
    this.element.style.transform = "scale(1.3)"
    setTimeout(() => {
      this.element.style.transform = ""
    }, 150)
  }
}