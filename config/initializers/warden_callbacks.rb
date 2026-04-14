Warden::Manager.before_logout do |user, auth, opts|
  if user
    # Account deletion can trigger logout with an in-memory destroyed record.
    # Skip DB update in that case, but still proceed with disconnect cleanup.
    user.update_columns(online: false) if user.persisted? && !user.destroyed?
    user.send(:broadcast_status_change) rescue nil
    ActionCable.server.remote_connections.where(current_user: user).disconnect
  end
end
