class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("SENDGRID_FROM_EMAIL", "noreply@cuhk-marketplace.com")
  layout "mailer"
end
