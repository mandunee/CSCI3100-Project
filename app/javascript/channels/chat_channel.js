import consumer from "channels/consumer"

let chatSubscription = null

const teardownChat = () => {
  if (chatSubscription) {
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
      const liveMessagesContainer = document.getElementById("messages")
      if (!liveMessagesContainer) return

      console.log("Message received!", data)
      liveMessagesContainer.insertAdjacentHTML("beforeend", data.message)
      
      const newMessage = liveMessagesContainer.lastElementChild
      if (data.user_id.toString() === currentUserId.toString()) {
        newMessage.classList.add("my-message")
      } else {
        newMessage.classList.add("other-message")
      }
      
      liveMessagesContainer.scrollTop = liveMessagesContainer.scrollHeight
    }
  })
}

document.addEventListener("turbo:load", initChat)
document.addEventListener("turbo:before-cache", teardownChat)