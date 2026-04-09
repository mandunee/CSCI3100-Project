module ItemsHelper
	def item_price(amount)
		format('$%.2f', amount.to_f)
	end

	def item_state_badge_class(state)
		case state
		when "Brand New"
			"bg-green-100 text-green-700"
		when "Like New"
			"bg-blue-100 text-blue-700"
		when "Good"
			"bg-yellow-100 text-yellow-700"
		else
			"bg-gray-100 text-gray-600"
		end
	end

	def user_display_name(user)
		[user.first_name, user.last_name]
			.map { |part| part.to_s.strip }
			.reject(&:blank?)
			.uniq
			.join(" ")
	end
end
