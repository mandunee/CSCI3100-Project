import consumer from "channels/consumer"

consumer.subscriptions.create("AppearanceChannel", {
  connected() {
    console.log("Connected to AppearanceChannel");
  },
  disconnected() {
    console.log("Disconnected from AppearanceChannel");
  },
  received(data) {
  }
});
