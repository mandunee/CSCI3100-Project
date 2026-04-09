class MessagesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_chat_room, only: [:create]

  def create
    @message = @chat_room.messages.new(message_params)
    @message.user = current_user

    if @message.save
      ActionCable.server.broadcast("chat_room_#{@chat_room.id}", {
        message: render_message(@message),
        user_id: @message.user_id
      })
      respond_to do |format|
        format.turbo_stream { head :ok }
        format.html { redirect_to @chat_room }
      end
    else
      respond_to do |format|
        format.turbo_stream { render 'chat_rooms/show', status: :unprocessable_content }
        format.html { render 'chat_rooms/show', status: :unprocessable_content }
      end
    end
  end

  private

  def set_chat_room
    @chat_room = ChatRoom.find(params[:chat_room_id])
    unless @chat_room.participant?(current_user)
      redirect_to chat_rooms_path, alert: "You are not authorized to view this chat room."
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to chat_rooms_path, alert: "This chat room no longer exists."
  end

  def message_params
    params.require(:message).permit(:content)
  end

  def render_message(message)
    render_to_string(partial: 'messages/message', formats: [:html], locals: { message: message, viewer_id: nil })
  end
end
