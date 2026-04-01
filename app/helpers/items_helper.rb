module ItemsHelper
	def item_price(amount)
		format('$%.2f', amount.to_f)
	end
end
