import consumer from "channels/consumer"

const initChat = () => {
  const messagesContainer = document.getElementById("messages")
  if (!messagesContainer) return;

  // Scroll to bottom immediately on load
  messagesContainer.scrollTop = messagesContainer.scrollHeight;

  const chatRoomId = messagesContainer.dataset.chatRoomId
  const currentUserId = messagesContainer.dataset.currentUserId

  consumer.subscriptions.create({ channel: "ChatChannel", chat_room_id: chatRoomId }, {
    connected() {
      console.log("Connected to the chat channel!")
    },

    disconnected() {
    },

    received(data) {
      console.log("Message received!", data)
      messagesContainer.insertAdjacentHTML("beforeend", data.message)
      
      const newMessage = messagesContainer.lastElementChild
      if (data.user_id.toString() === currentUserId.toString()) {
        newMessage.classList.add("my-message")
      } else {
        newMessage.classList.add("other-message")
      }
      
      messagesContainer.scrollTop = messagesContainer.scrollHeight
    }
  })
}

document.addEventListener("turbo:load", initChat)
document.addEventListener("DOMContentLoaded", initChat)