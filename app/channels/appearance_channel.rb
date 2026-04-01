class AppearanceChannel < ApplicationCable::Channel
  def subscribed
    puts "\n\n=== APPEARANCE CHANNEL SUBSCRIBED: #{current_user.first_name} ===\n\n"
    current_user.update!(online: true)
  end

  def unsubscribed
    puts "\n\n=== APPEARANCE CHANNEL UNSUBSCRIBED: #{current_user.first_name} ===\n\n"
    current_user.update!(online: false)
  end
end
