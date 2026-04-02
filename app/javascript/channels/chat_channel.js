import consumer from "channels/consumer"

let chatSubscription = null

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

const initChat = () => {
  teardownChat()

  const messagesContainer = document.getElementById("messages")
  if (!messagesContainer) return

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

      console.log("Message received!", data)
      liveMessagesContainer.insertAdjacentHTML("beforeend", data.message)
      
      const newMessage = liveMessagesContainer.lastElementChild
      if (data.user_id.toString() === currentUserId.toString()) {
        newMessage.classList.add("my-message")
      } else {
        newMessage.classList.add("other-message")
        markRoomRead(chatRoomId)
      }
      
      liveMessagesContainer.scrollTop = liveMessagesContainer.scrollHeight
    }
  })
}

document.addEventListener("turbo:load", initChat)
document.addEventListener("turbo:before-cache", teardownChat)
document.addEventListener("turbo:before-visit", teardownChat)
window.addEventListener("pagehide", teardownChat)
window.addEventListener("beforeunload", teardownChat)