Warden::Manager.before_logout do |user, auth, opts|
  if user
    user.update_columns(online: false)
    user.send(:broadcast_status_change) rescue nil
    ActionCable.server.remote_connections.where(current_user: user).disconnect
  end
end
