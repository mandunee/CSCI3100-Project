import consumer from "channels/consumer"

let typingSubscription = null
let typingInput = null
let typingForm = null
let inputHandler = null
let submitHandler = null
let idleTimer = null
let isTyping = false

const teardownTypingChannel = () => {
  if (idleTimer) {
    clearTimeout(idleTimer)
    idleTimer = null
  }

  if (typingInput && inputHandler) {
    typingInput.removeEventListener("input", inputHandler)
  }

  if (typingForm && submitHandler) {
    typingForm.removeEventListener("submit", submitHandler)
  }

  if (typingSubscription) {
    if (isTyping) typingSubscription.perform("stop_typing")
    typingSubscription.unsubscribe()
    typingSubscription = null
  }

  typingInput = null
  typingForm = null
  inputHandler = null
  submitHandler = null
  isTyping = false
}

const initTypingChannel = () => {
  teardownTypingChannel()

  const messagesContainer = document.getElementById("messages")
  const messageInput = document.getElementById("message_content")
  const messageForm = document.getElementById("new_message")
  const typingIndicator = document.getElementById("typing-indicator")

  if (!messagesContainer || !messageInput || !typingIndicator) return

  const chatRoomId = messagesContainer.dataset.chatRoomId
  const currentUserId = messagesContainer.dataset.currentUserId
  const otherUserId = messagesContainer.dataset.otherUserId

  typingInput = messageInput
  typingForm = messageForm

  typingSubscription = consumer.subscriptions.create({ channel: "TypingChannel", chat_room_id: chatRoomId }, {
    received(data) {
      const liveTypingIndicator = document.getElementById("typing-indicator")
      if (!liveTypingIndicator) return
      if (!data || !data.user_id || data.user_id.toString() === currentUserId.toString()) return
      if (otherUserId && data.user_id.toString() !== otherUserId.toString()) return

      liveTypingIndicator.textContent = data.typing ? ` - ${data.user_name} is typing...` : ""
    }
  })

  const stopTyping = () => {
    if (!isTyping) return
    typingSubscription.perform("stop_typing")
    isTyping = false
  }

  inputHandler = () => {
    if (typingInput.value.trim().length === 0) {
      if (idleTimer) clearTimeout(idleTimer)
      stopTyping()
      return
    }

    if (!isTyping) {
      typingSubscription.perform("start_typing")
      isTyping = true
    }

    if (idleTimer) clearTimeout(idleTimer)
    idleTimer = setTimeout(() => {
      stopTyping()
    }, 2000)
  }

  typingInput.addEventListener("input", inputHandler)

  if (typingForm) {
    submitHandler = () => {
      if (idleTimer) clearTimeout(idleTimer)
      stopTyping()
    }

    typingForm.addEventListener("submit", submitHandler)
  }
}

document.addEventListener("turbo:load", initTypingChannel)
document.addEventListener("turbo:before-cache", teardownTypingChannel)
