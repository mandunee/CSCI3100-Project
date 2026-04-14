module ApplicationHelper
	def hostel_options_for_user_form(college_id:)
		Hostel.grouped_options_for_select(college_id: college_id)
	end

	def hostel_options_by_college_json
		@hostel_options_by_college_json ||= Hostel.includes(:college)
			.ordered
			.group_by(&:college_id)
			.transform_values { |hostels| hostels.map { |hostel| [hostel.name, hostel.id] } }
			.transform_keys { |college_id| college_id.nil? ? "university" : college_id.to_s }
			.to_json
	end
end
