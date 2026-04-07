import consumer from "channels/consumer"

let chatSubscription = null

const MESSAGE_ALIGN_CLASSES = {
  mine: {
    justify: "justify-end",
    bubble: ["bg-primary-600", "text-white", "rounded-2xl", "rounded-br-sm"],
    removeBubble: ["bg-white", "text-gray-900", "rounded-bl-sm", "shadow-sm", "border", "border-gray-100"],
    time: "text-right",
    removeTime: "text-left"
  },
  other: {
    justify: "justify-start",
    bubble: ["bg-white", "text-gray-900", "rounded-2xl", "rounded-bl-sm", "shadow-sm", "border", "border-gray-100"],
    removeBubble: ["bg-primary-600", "text-white", "rounded-br-sm"],
    time: "text-left",
    removeTime: "text-right"
  }
}

const BOTTOM_STICKY_THRESHOLD = 80

const markRoomRead = (chatRoomId) => {
  const csrfMeta = document.querySelector('meta[name="csrf-token"]')
  const csrfToken = csrfMeta ? csrfMeta.getAttribute("content") : null

  fetch(`/chat_rooms/${chatRoomId}/mark_read`, {
    method: "PATCH",
    headers: {
      "X-CSRF-Token": csrfToken,
      "Accept": "text/html,application/xhtml+xml"
    },
    credentials: "same-origin"
  }).catch((error) => {
    console.warn("Unable to mark room as read", error)
  })
}

const teardownChat = () => {
  if (chatSubscription) {
    try {
      chatSubscription.perform("leave_room")
    } catch (error) {
      console.warn("Unable to notify leave_room", error)
    }
    chatSubscription.unsubscribe()
    chatSubscription = null
  }
}

const applyMessageAlignment = (messageEl, isMine) => {
  const mode = isMine ? MESSAGE_ALIGN_CLASSES.mine : MESSAGE_ALIGN_CLASSES.other
  messageEl.classList.remove("justify-start", "justify-end")
  messageEl.classList.add(mode.justify)

  const avatar = messageEl.querySelector(".message-avatar")
  if (avatar) avatar.classList.toggle("hidden", isMine)

  const bubble = messageEl.querySelector(".message-bubble")
  if (bubble) {
    bubble.classList.remove(...mode.removeBubble)
    bubble.classList.add(...mode.bubble)
  }

  const timestamp = messageEl.querySelector(".message-time")
  if (timestamp) {
    timestamp.classList.remove(mode.removeTime)
    timestamp.classList.add(mode.time)
  }
}

const isNearBottom = (container) => {
  const distanceToBottom = container.scrollHeight - container.scrollTop - container.clientHeight
  return distanceToBottom <= BOTTOM_STICKY_THRESHOLD
}

const setupMessageComposer = () => {
  const form = document.getElementById("new_message")
  const textarea = document.getElementById("message_content")
  if (!form || !textarea || textarea.dataset.chatBound === "true") return

  const maxHeight = 112
  const resizeComposer = () => {
    textarea.style.height = "auto"
    const nextHeight = Math.min(textarea.scrollHeight, maxHeight)
    textarea.style.height = `${nextHeight}px`
    textarea.style.overflowY = textarea.scrollHeight > maxHeight ? "auto" : "hidden"
  }

  textarea.addEventListener("input", resizeComposer)
  textarea.addEventListener("keydown", (event) => {
    if (event.key !== "Enter" || event.shiftKey) return
    event.preventDefault()
    if (textarea.value.trim().length === 0) return
    form.requestSubmit()
  })

  form.addEventListener("ajax:success", () => {
    textarea.value = ""
    resizeComposer()
  })

  form.addEventListener("turbo:submit-end", (event) => {
    if (!event.detail.success) return
    textarea.value = ""
    resizeComposer()
  })

  resizeComposer()
  textarea.dataset.chatBound = "true"
}

const initChat = () => {
  teardownChat()

  const messagesContainer = document.getElementById("messages")
  if (!messagesContainer) return

  setupMessageComposer()

  // Scroll to bottom immediately on load
  messagesContainer.scrollTop = messagesContainer.scrollHeight

  const chatRoomId = messagesContainer.dataset.chatRoomId
  const currentUserId = messagesContainer.dataset.currentUserId

  chatSubscription = consumer.subscriptions.create({ channel: "ChatChannel", chat_room_id: chatRoomId }, {
    connected() {
      console.log("Connected to the chat channel!")
    },

    disconnected() {
    },

    received(data) {
      const expectedPath = `/chat_rooms/${chatRoomId}`
      if (window.location.pathname !== expectedPath) {
        teardownChat()
        return
      }

      const liveMessagesContainer = document.getElementById("messages")
      if (!liveMessagesContainer || liveMessagesContainer.dataset.chatRoomId.toString() !== chatRoomId.toString()) {
        teardownChat()
        return
      }

      const shouldStickToBottom = isNearBottom(liveMessagesContainer)

      console.log("Message received!", data)
      liveMessagesContainer.insertAdjacentHTML("beforeend", data.message)
      
      const newMessage = liveMessagesContainer.lastElementChild
      const senderId = newMessage?.dataset?.senderId || data.user_id
      if (newMessage) {
        applyMessageAlignment(newMessage, senderId.toString() === currentUserId.toString())
      }

      if (senderId.toString() !== currentUserId.toString()) {
        markRoomRead(chatRoomId)
      }
      
      const sentByCurrentUser = senderId.toString() === currentUserId.toString()
      if (shouldStickToBottom || sentByCurrentUser) {
        liveMessagesContainer.scrollTop = liveMessagesContainer.scrollHeight
      }
    }
  })
}

document.addEventListener("turbo:load", initChat)
document.addEventListener("turbo:before-cache", teardownChat)
document.addEventListener("turbo:before-visit", teardownChat)
window.addEventListener("pagehide", teardownChat)
window.addEventListener("beforeunload", teardownChat)
