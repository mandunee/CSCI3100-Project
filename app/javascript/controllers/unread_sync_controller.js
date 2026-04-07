import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    url: String,
    userId: Number,
    interval: { type: Number, default: 2500 }
  }

  connect() {
    this.syncInProgress = false
    this.syncUnreadCounts()
    this.startTimer()

    this.boundSync = this.syncUnreadCounts.bind(this)
    window.addEventListener("focus", this.boundSync)
    window.addEventListener("pageshow", this.boundSync)
    document.addEventListener("visibilitychange", this.onVisibilityChange)
  }

  disconnect() {
    if (this.timerId) clearInterval(this.timerId)
    this.timerId = null

    if (this.abortController) this.abortController.abort()
    this.abortController = null

    window.removeEventListener("focus", this.boundSync)
    window.removeEventListener("pageshow", this.boundSync)
    document.removeEventListener("visibilitychange", this.onVisibilityChange)
  }

  onVisibilityChange = () => {
    if (document.visibilityState === "visible") this.syncUnreadCounts()
  }

  startTimer() {
    if (this.intervalValue <= 0) return

    this.timerId = setInterval(() => {
      this.syncUnreadCounts()
    }, this.intervalValue)
  }

  async syncUnreadCounts() {
    if (this.syncInProgress) return
    if (!this.hasUrlValue) return

    this.syncInProgress = true

    if (this.abortController) this.abortController.abort()
    this.abortController = new AbortController()

    try {
      const response = await fetch(this.urlValue, {
        method: "GET",
        headers: { "Accept": "application/json" },
        cache: "no-store",
        credentials: "same-origin",
        signal: this.abortController.signal
      })

      if (!response.ok) return

      const payload = await response.json()
      this.applySnapshot(payload)
    } catch (error) {
      if (error.name !== "AbortError") {
        console.warn("Unread sync failed", error)
      }
    } finally {
      this.syncInProgress = false
    }
  }

  applySnapshot(payload) {
    const userId = payload.user_id || this.userIdValue
    if (!userId) return
    const unreadTotal = payload.unread_total || 0

    const totalNode = document.getElementById(`user_${userId}_unread_total`)
    if (totalNode) {
      totalNode.textContent = unreadTotal
    }

    this.updateGlobalIndicators(userId, unreadTotal)
    this.updateInboxPanel(userId, payload)

    const roomCounts = payload.chat_rooms || {}
    Object.entries(roomCounts).forEach(([chatRoomId, count]) => {
      const badgeNode = document.getElementById(`chat_room_${chatRoomId}_unread_for_${userId}`)
      if (!badgeNode) return

      badgeNode.textContent = count > 0 ? `${count} unread` : ""
    })
  }

  updateGlobalIndicators(userId, unreadTotal) {
    const indicatorIds = [
      `user_${userId}_unread_indicator`,
      `user_${userId}_mobile_unread_indicator`
    ]

    indicatorIds.forEach((id) => {
      const node = document.getElementById(id)
      if (!node) return

      node.classList.toggle("hidden", unreadTotal <= 0)
    })
  }

  updateInboxPanel(userId, payload) {
    const inboxPanelNode = document.getElementById(`user_${userId}_inbox_panel`)
    if (!inboxPanelNode || !payload.inbox_panel_html) return

    const nextRoomIds = payload.inbox_room_ids || ""
    if (inboxPanelNode.dataset.inboxRoomIds === nextRoomIds) return

    inboxPanelNode.outerHTML = payload.inbox_panel_html
  }
}
