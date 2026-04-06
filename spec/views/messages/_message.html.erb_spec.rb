require 'rails_helper'

RSpec.describe "messages/_message.html.erb", type: :view do
  let(:user) { instance_double(User, first_name: "Bob") }
  let(:other_user) { instance_double(User, first_name: "Sam") }

  it "renders message timestamp in Hong Kong time" do
    utc_time = Time.utc(2026, 4, 1, 4, 5, 0)
    message = instance_double(Message, user: user, user_id: 10, content: "Hello", created_at: utc_time)

    render partial: "messages/message", locals: { message: message, viewer_id: 10 }

    expect(rendered).to include("12:05 PM")
    expect(rendered).to include('data-sender-id="10"')
    expect(rendered).to include("justify-end")
  end

  it "renders received message alignment when viewer is another user" do
    message = instance_double(Message, user: other_user, user_id: 11, content: "Incoming", created_at: Time.current)

    render partial: "messages/message", locals: { message: message, viewer_id: 10 }

    expect(rendered).to include("justify-start")
    expect(rendered).to include("message-avatar")
  end

  it "defaults to non-owner styling when viewer context is nil" do
    message = instance_double(Message, user: other_user, user_id: 11, content: "Broadcast", created_at: Time.current)

    render partial: "messages/message", locals: { message: message, viewer_id: nil }

    expect(rendered).to include("justify-start")
    expect(rendered).to include('data-sender-id="11"')
  end

  it "preserves newlines in message content" do
    message = instance_double(Message, user: user, user_id: 10, content: "Line one\nLine two", created_at: Time.current)

    render partial: "messages/message", locals: { message: message, viewer_id: 10 }

    expect(rendered).to include("whitespace-pre-wrap")
    expect(rendered).to include("Line one\nLine two")
  end
end