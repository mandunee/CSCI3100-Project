module MessagesHelper
	def chat_timestamp(timestamp)
		(timestamp || Time.current).in_time_zone.strftime('%I:%M %p')
	end
end
