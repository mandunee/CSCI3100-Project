require 'rails_helper'

RSpec.describe "messages/_message.html.erb", type: :view do
  let(:user) { instance_double(User, first_name: "Bob") }

  it "renders message timestamp in Hong Kong time" do
    utc_time = Time.utc(2026, 4, 1, 4, 5, 0)
    message = instance_double(Message, user: user, content: "Hello", created_at: utc_time)

    allow(view).to receive(:current_user).and_return(user)

    render partial: "messages/message", locals: { message: message }

    expect(rendered).to include("12:05 PM")
  end
end
