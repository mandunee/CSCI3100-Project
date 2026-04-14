require "rails_helper"

RSpec.describe Users::DeviseMailer, type: :mailer do
  before do
    ActionMailer::Base.default_url_options[:host] = "example.test"
  end

  let(:college) { College.create!(name: "Chung Chi College") }
  let(:user) do
    User.create!(
      email: "devise-mailer@example.com",
      password: "password123",
      first_name: "Devise",
      last_name: "Mailer",
      college: college
    )
  end

  it "builds reset password instructions email" do
    mail = described_class.reset_password_instructions(user, "reset-token-123")

    expect(mail.to).to eq([user.email])
    expect(mail.subject).to be_present
    expect(mail.body.encoded).to include("reset")
  end

  it "builds email changed notification" do
    mail = described_class.email_changed(user)

    expect(mail.to).to eq([user.email])
    expect(mail.subject).to be_present
  end

  it "builds password changed notification" do
    mail = described_class.password_change(user)

    expect(mail.to).to eq([user.email])
    expect(mail.subject).to be_present
  end
end
