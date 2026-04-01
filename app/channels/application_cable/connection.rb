module ApplicationCable
  class Connection < ActionCable::Connection::Base
    identified_by :current_user

    def connect
      self.current_user = find_verified_user
    end

    private

    def find_verified_user
      if verified_user = env['warden']&.user
        verified_user
      elsif session_key = Rails.application.config.session_options[:key]
        if cookies.encrypted[session_key] && user_id = cookies.encrypted[session_key].dig('warden.user.user.key', 0, 0)
          User.find_by(id: user_id) || reject_unauthorized_connection
        else
          reject_unauthorized_connection
        end
      else
        reject_unauthorized_connection
      end
    end
  end
end
