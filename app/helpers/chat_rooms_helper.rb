module ChatRoomsHelper
	def chat_partner_label(chat_room, current_user)
		if chat_room.buyer == current_user
			"#{chat_room.seller.first_name} (Seller)"
		else
			"#{chat_room.buyer.first_name} (Buyer)"
		end
	end
end
